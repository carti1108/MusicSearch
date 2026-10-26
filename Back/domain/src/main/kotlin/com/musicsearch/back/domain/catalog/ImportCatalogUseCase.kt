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
 * - 곡이 아닌 제목([TrackTitleRules])은 건너뛴다.
 * - 같은 곡(정규화 키)은 장르를 합치고 가장 이른 발매일을 남긴다.
 * - 곡이 실린 발매 수를 세어, 아티스트당 상위 [maxTracksPerArtist]곡만 남기고 그 수로 인기도(0~1)를 정한다.
 * - 이미 있는 곡의 ID·ISRC는 그대로 두고, 인기도는 기존 값(차트)과 큰 쪽을 쓴다.
 */
class ImportCatalogUseCase(
    private val selection: ImportSelection,
    private val catalog: TrackCatalog,
    private val reloader: CatalogSnapshotReloader,
    private val clock: Clock,
    private val maxTracksPerArtist: Int = DEFAULT_MAX_TRACKS_PER_ARTIST,
) {

    data class ImportReport(val releasesRead: Int, val releasesSelected: Int, val added: Int, val updated: Int)

    /** @param limit 앞에서부터 읽을 발매 수(빠른 확인 모드). null이면 끝까지 */
    fun execute(source: CatalogImportSource, limit: Int? = null): ImportReport {
        val existing = catalog.loadAll()
        val existingIds = existing.map { it.id }.toSet()
        val byId = existing.associateBy { it.id }.toMutableMap()
        val idByKey = existing.associate { it.key to it.id }.toMutableMap()
        val releaseCounts = HashMap<String, Int>()
        var read = 0
        var selected = 0

        source.forEachRelease(limit) { release ->
            read++
            val genres = release.genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()
            val idsInRelease = HashSet<String>()
            for (track in release.tracks) {
                val sourceArtist = track.artists.ifEmpty { release.artists }.firstOrNull() ?: continue
                val artist = sourceArtist.name.trim()
                if (track.title.isBlank() || TrackTitleRules.isNotSong(track.title)) continue
                if (artist.isBlank() || !selection.accepts(sourceArtist, release)) continue
                val key = TrackKey.of(track.title, artist)
                val id = idByKey.getOrPut(key) { "key:$key" }
                byId[id] = byId[id]?.merge(genres, release.releaseDate) ?: newTrack(id, track.title, artist, genres, release.releaseDate)
                idsInRelease += id
            }
            // 같은 발매 안에 같은 곡이 두 번 있어도 한 번만 센다
            idsInRelease.forEach { releaseCounts.merge(it, 1, Int::plus) }
            if (idsInRelease.isNotEmpty()) selected++
        }

        val kept = topPerArtist(releaseCounts, byId)
        val maxCount = kept.maxOfOrNull { releaseCounts.getValue(it.id) } ?: 0
        val toSave = kept.map { it.copy(popularity = maxOf(it.popularity, popularityOf(releaseCounts.getValue(it.id), maxCount))) }
        toSave.chunked(BATCH_SIZE).forEach(catalog::upsert)
        catalog.markRefreshed(clock.instant())
        reloader.reload()
        val added = toSave.count { it.id !in existingIds }
        return ImportReport(read, selected, added, toSave.size - added)
    }

    /** 아티스트별로 실린 발매 수가 많은 순(같으면 이른 발매일 순) 상위 [maxTracksPerArtist]곡 */
    private fun topPerArtist(releaseCounts: Map<String, Int>, byId: Map<String, CatalogTrack>): List<CatalogTrack> =
        releaseCounts.keys.map(byId::getValue)
            .groupBy { it.artistKey }
            .values
            .flatMap { tracks ->
                tracks.sortedWith(
                    compareByDescending<CatalogTrack> { releaseCounts.getValue(it.id) }
                        .thenBy { it.releaseDate ?: "9999" }
                        .thenBy { it.title },
                ).take(maxTracksPerArtist)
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
    }
}
