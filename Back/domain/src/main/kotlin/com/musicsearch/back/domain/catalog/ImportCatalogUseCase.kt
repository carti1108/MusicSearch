package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.TrackKey
import java.time.Clock
import java.util.Locale
import kotlin.math.ln

/**
 * 원본(덤프)에서 선택 기준에 맞는 곡만 카탈로그로 옮긴다 (REC-001 3절, ADR-0011).
 *
 * 원본 형식·선택 기준·저장소는 모두 포트라 이 클래스는 Discogs도 SQLite도 모른다.
 * - 발매 단위: 시드 아티스트 곡이 있는 발매 중 [ReleaseRules]에 걸리는 발매(비공식·영상 전용·비음악·시험용)는 통째로 건너뛴다.
 * - 곡 단위: 곡이 아닌 제목([TrackTitleRules])은 건너뛴다. 끝난 뒤 정식 유통 흔적이 없는 곡, 데모로만 있는 곡을 뺀다.
 * - 같은 곡(정규화 키)은 장르를 합치고 가장 이른 발매일을 남기며, 표시 제목은 가장 깔끔한 제목을 고른다.
 * - 곡이 실린 발매 수로 아티스트당 상위 [maxTracksPerArtist]곡만 남기고 인기도(0~1)를 정한다.
 * - 이미 있는 곡의 ID·ISRC는 그대로 두고, 인기도는 기존 값(차트)과 큰 쪽을 쓴다.
 */
class ImportCatalogUseCase(
    private val selection: ImportSelection,
    private val catalog: TrackCatalog,
    private val reloader: CatalogSnapshotReloader,
    private val clock: Clock,
    private val maxTracksPerArtist: Int = DEFAULT_MAX_TRACKS_PER_ARTIST,
) {

    /**
     * @property excluded 제외 사유별 수. 발매 단위 사유(unofficial, video-only, non-music, non-retail)는 발매 수,
     *   곡 단위 사유(not-song, no-distribution, demo-only, over-cap)는 곡 수
     * @property samples 사유별 예시 최대 [SAMPLE_SIZE]개 (`아티스트 — 제목`), 규칙 검토용
     */
    data class ImportReport(
        val releasesRead: Int,
        val releasesSelected: Int,
        val added: Int,
        val updated: Int,
        val excluded: Map<String, Int> = emptyMap(),
        val samples: Map<String, List<String>> = emptyMap(),
    )

    /** 한 곡에 대해 이번 가져오기에서 모은 것 */
    private class Seen {
        var releases = 0
        var grouped = false
        val titles = HashMap<String, Int>()
    }

    private class Tally {
        val excluded = linkedMapOf<String, Int>()
        val samples = linkedMapOf<String, MutableList<String>>()

        fun add(reason: String, example: String, count: Int = 1) {
            excluded.merge(reason, count, Int::plus)
            val list = samples.getOrPut(reason) { mutableListOf() }
            if (list.size < SAMPLE_SIZE) list += example
        }
    }

    /** @param limit 앞에서부터 읽을 발매 수(빠른 확인 모드). null이면 끝까지 */
    fun execute(source: CatalogImportSource, limit: Int? = null): ImportReport {
        val existing = catalog.loadAll()
        val existingIds = existing.map { it.id }.toSet()
        val byId = existing.associateBy { it.id }.toMutableMap()
        val idByKey = existing.associate { it.key to it.id }.toMutableMap()
        val seen = HashMap<String, Seen>()
        val tally = Tally()
        var read = 0
        var selected = 0

        source.forEachRelease(limit) { release ->
            read++
            val picked = pickTracks(release, tally)
            if (picked.isEmpty()) return@forEachRelease
            ReleaseRules.violation(release)?.let { reason ->
                tally.add(reason, picked.first().let { "${it.second} — ${it.first}" })
                return@forEachRelease
            }
            selected++
            val genres = release.genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()
            val idsInRelease = HashSet<String>()
            for ((title, artist) in picked) {
                val key = TrackKey.of(title, artist)
                val id = idByKey.getOrPut(key) { "key:$key" }
                byId[id] = byId[id]?.merge(genres, release.releaseDate) ?: newTrack(id, title, artist, genres, release.releaseDate)
                val s = seen.getOrPut(id) { Seen() }
                s.titles.merge(title.trim(), 1, Int::plus)
                if (release.grouped) s.grouped = true
                // 같은 발매 안에 같은 곡이 두 번 있어도 한 번만 센다
                if (idsInRelease.add(id)) s.releases++
            }
        }

        val candidates = seen.keys.mapNotNull { id -> keepOrExclude(byId.getValue(id), seen.getValue(id), tally) }
        val kept = topPerArtist(candidates, seen, tally)
        val maxCount = kept.maxOfOrNull { seen.getValue(it.id).releases } ?: 0
        val toSave = kept.map { track ->
            val s = seen.getValue(track.id)
            track.copy(
                title = cleanestTitle(s.titles, track.title),
                popularity = maxOf(track.popularity, popularityOf(s.releases, maxCount)),
            )
        }
        toSave.chunked(BATCH_SIZE).forEach(catalog::upsert)
        catalog.markRefreshed(clock.instant())
        reloader.reload()
        val added = toSave.count { it.id !in existingIds }
        return ImportReport(read, selected, added, toSave.size - added, tally.excluded, tally.samples)
    }

    /** 선택 기준에 맞는 아티스트의 실제 곡만 (곡명, 아티스트) 목록으로. 곡이 아닌 제목은 세고 뺀다 */
    private fun pickTracks(release: SourceRelease, tally: Tally): List<Pair<String, String>> {
        val picked = mutableListOf<Pair<String, String>>()
        for (track in release.tracks) {
            val sourceArtist = track.artists.ifEmpty { release.artists }.firstOrNull() ?: continue
            val artist = sourceArtist.name.trim()
            if (track.title.isBlank() || artist.isBlank() || !selection.accepts(sourceArtist, release)) continue
            if (TrackTitleRules.isNotSong(track.title)) {
                // 발매 단위로 걸러질 발매의 곡까지 세지 않도록, 발매 규칙을 통과한 발매만 센다
                if (ReleaseRules.violation(release) == null) tally.add(NOT_SONG, "$artist — ${track.title.trim()}")
                continue
            }
            picked += track.title to artist
        }
        return picked
    }

    /** 정식 유통 흔적이 없는 곡(⑤)과 데모로만 있는 곡(⑥)은 null */
    private fun keepOrExclude(track: CatalogTrack, s: Seen, tally: Tally): CatalogTrack? = when {
        !s.grouped && s.releases < MIN_RELEASES_WITHOUT_GROUP -> null.also { tally.add(NO_DISTRIBUTION, "${track.artist} — ${track.title}") }
        s.titles.keys.all(TrackTitleRules::isDemo) -> null.also { tally.add(DEMO_ONLY, "${track.artist} — ${track.title}") }
        else -> track
    }

    /** 아티스트별로 실린 발매 수가 많은 순(같으면 이른 발매일 순) 상위 [maxTracksPerArtist]곡 */
    private fun topPerArtist(tracks: List<CatalogTrack>, seen: Map<String, Seen>, tally: Tally): List<CatalogTrack> =
        tracks.groupBy { it.artistKey }.values.flatMap { group ->
            val sorted = group.sortedWith(
                compareByDescending<CatalogTrack> { seen.getValue(it.id).releases }
                    .thenBy { it.releaseDate ?: "9999" }
                    .thenBy { it.title },
            )
            sorted.drop(maxTracksPerArtist).forEach { tally.add(OVER_CAP, "${it.artist} — ${it.title}") }
            sorted.take(maxTracksPerArtist)
        }

    /** 꼬리 없는 제목 → 더 많이 실린 제목 → 더 짧은 제목 (REC-001 같은 곡 판정). 데모 제목은 다른 제목이 있으면 고르지 않는다 */
    private fun cleanestTitle(titles: Map<String, Int>, fallback: String): String {
        val pool = titles.filterKeys { !TrackTitleRules.isDemo(it) }.ifEmpty { titles }
        return pool.entries.minWithOrNull(
            compareBy<Map.Entry<String, Int>> { TrackTitleRules.hasVersionTail(it.key) }
                .thenByDescending { it.value }
                .thenBy { it.key.length },
        )?.key ?: fallback
    }

    // 발매 수는 몇 개에서 수천 개까지 퍼져 있어 로그로 눌러 0~1로 맞춘다
    private fun popularityOf(count: Int, maxCount: Int): Double =
        if (maxCount <= 0) 0.0 else ln(1.0 + count) / ln(1.0 + maxCount)

    private fun CatalogTrack.merge(genres: Set<String>, releaseDate: String?) = copy(
        genres = this.genres + genres,
        releaseDate = listOfNotNull(this.releaseDate, releaseDate).minOrNull(),
    )

    private fun newTrack(id: String, title: String, artist: String, genres: Set<String>, releaseDate: String?) = CatalogTrack(
        id = id,
        title = title.trim(),
        artist = artist,
        isrc = null,
        mbid = null,
        releaseDate = releaseDate,
        genres = genres,
        popularity = 0.0,
    )

    companion object {
        const val DEFAULT_MAX_TRACKS_PER_ARTIST = 100
        private const val BATCH_SIZE = 1_000
        private const val SAMPLE_SIZE = 20
        private const val MIN_RELEASES_WITHOUT_GROUP = 2
        private const val NOT_SONG = "not-song"
        private const val NO_DISTRIBUTION = "no-distribution"
        private const val DEMO_ONLY = "demo-only"
        private const val OVER_CAP = "over-cap"
    }
}
