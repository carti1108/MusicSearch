package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.TrackKey
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import java.time.Clock
import java.time.Duration
import java.time.LocalDate
import java.util.Locale

/**
 * 카탈로그 수집 (REC-001 3절).
 *
 * 수집원에서 곡 받기 → 같은 곡 병합·저장 → 차트 순위 기록 → 장르 없는 곡에 장르 채우기(직접 지정 → 곡 장르 → 수집원 장르)
 * → 처음 보는 장르의 상위 장르 저장 → 인기도 갱신 → 새 스냅샷으로 교체 → 수집 시각 기록.
 *
 * 수집원 하나나 곡 하나가 실패해도 나머지는 진행한다. 장르를 못 받은 곡은 다음 실행에서 다시 조회한다.
 * 동시 실행 방지는 호출하는 쪽(스케줄러)이 한다.
 */
class RefreshCatalogUseCase(
    private val sources: List<TrackSource>,
    private val genreSource: GenreSource,
    private val overrides: GenreOverrides,
    private val catalog: TrackCatalog,
    private val snapshots: CatalogSnapshotHolder,
    private val vectorizer: TrackVectorizer,
    private val clock: Clock,
) {

    data class RefreshReport(val added: Int, val updated: Int, val genresFilled: Int, val failedSources: List<String>)

    fun execute(): RefreshReport {
        val failedSources = mutableListOf<String>()
        val sourced = sources.flatMap { source ->
            try {
                source.fetch()
            } catch (e: RuntimeException) {
                failedSources += source.name
                emptyList()
            }
        }.filter { it.title.isNotBlank() && it.artist.isNotBlank() }
            .map { it.copy(isrc = normalizeIsrc(it.isrc)) }

        val merge = mergeIntoCatalog(sourced)
        // 장르 채우기는 첫 적재 때 수십 시간 걸리므로, 받은 곡부터 먼저 스냅샷에 올린다
        replaceSnapshot()
        val genresFilled = fillMissingGenres(merge.sourceGenres)
        saveNewGenreParents()
        refreshPopularity()
        replaceSnapshot()

        val allSourcesFailed = sources.isNotEmpty() && failedSources.size == sources.size
        if (!allSourcesFailed) catalog.markRefreshed(clock.instant())
        return RefreshReport(merge.added, merge.updated, genresFilled, failedSources)
    }

    /** 마지막 수집이 [maxAge]보다 오래됐거나 기록이 없으면 true */
    fun isStale(maxAge: Duration): Boolean {
        val last = catalog.lastRefreshedAt() ?: return true
        return Duration.between(last, clock.instant()) > maxAge
    }

    private class MergeResult(val added: Int, val updated: Int, val sourceGenres: Map<String, Set<String>>)

    private fun replaceSnapshot() = snapshots.replace(CatalogSnapshot(catalog.loadAll().map(overrides::applyTo), vectorizer))

    /**
     * 같은 곡 (WTR-010): ISRC가 같으면 같은 곡. ISRC로 못 찾으면 정규화 키가 같은 곡이되, 둘 다 ISRC가 있으면서 다르면 다른 곡.
     * 비어 있는 ISRC·발매일만 채운다.
     */
    private fun mergeIntoCatalog(sourced: List<SourcedTrack>): MergeResult {
        val existing = catalog.loadAll()
        val existingIds = existing.map { it.id }.toSet()
        val byId = existing.associateBy { it.id }.toMutableMap()
        val idByIsrc = existing.mapNotNull { t -> t.isrc?.let { it to t.id } }.toMap().toMutableMap()
        val idByKey = existing.associate { it.key to it.id }.toMutableMap()
        val touched = linkedSetOf<String>()
        val sourceGenres = mutableMapOf<String, Set<String>>()
        val ranks = mutableListOf<ChartRank>()
        val week = PopularityCalculator.weekOf(LocalDate.now(clock))

        for (item in sourced) {
            val key = TrackKey.of(item.title, item.artist)
            val id = item.isrc?.let(idByIsrc::get)
                ?: idByKey[key]?.takeIf { item.isrc == null || byId.getValue(it).isrc == null }
            val merged = id?.let { byId.getValue(it).fillFrom(item) } ?: newTrack(item, key)
            byId[merged.id] = merged
            idByKey.putIfAbsent(key, merged.id)
            merged.isrc?.let { idByIsrc[it] = merged.id }
            touched += merged.id
            if (item.sourceGenres.isNotEmpty()) sourceGenres.putIfAbsent(merged.id, normalize(item.sourceGenres))
            item.chart?.let { ranks += ChartRank(merged.id, it.country, week, it.rank) }
        }

        catalog.upsert(touched.map(byId::getValue))
        catalog.recordRanks(ranks)
        val added = touched.count { it !in existingIds }
        return MergeResult(added, touched.size - added, sourceGenres)
    }

    private fun newTrack(item: SourcedTrack, key: String) = CatalogTrack(
        id = item.isrc?.let { "isrc:$it" } ?: "key:$key",
        title = item.title.trim(),
        artist = item.artist.trim(),
        isrc = item.isrc,
        mbid = null,
        releaseDate = item.releaseDate,
        genres = emptySet(),
        popularity = 0.0,
    )

    private fun CatalogTrack.fillFrom(item: SourcedTrack) =
        copy(isrc = isrc ?: item.isrc, releaseDate = releaseDate ?: item.releaseDate)

    /**
     * 직접 지정이 있는 곡은 외부 조회를 하지 않는다(스냅샷에서 지정 장르로 덮어쓴다).
     * 나머지는 곡 장르 → 수집원 장르. 아티스트 장르는 쓰지 않는다. 한 곡의 조회 실패는 그 곡만 건너뛰고 다음 실행에서 다시 조회한다.
     * 어댑터의 응답 형식 오류 같은 예상 못 한 예외도 같은 방식으로 건너뛴다(수집 전체를 멈추지 않도록).
     * [SNAPSHOT_EVERY]곡마다 스냅샷을 교체해, 긴 첫 적재 중에도 장르를 받은 곡부터 추천에 쓴다.
     */
    private fun fillMissingGenres(sourceGenres: Map<String, Set<String>>): Int {
        var filled = 0
        for (track in catalog.tracksWithoutGenres(Int.MAX_VALUE)) {
            if (overrides.genresOf(track.title, track.artist).isNotEmpty()) continue
            val genres = try {
                genreSource.recordingGenres(track.isrc, track.title, track.artist)
                    .ifEmpty { sourceGenres[track.id].orEmpty() }
            } catch (e: RuntimeException) {
                continue
            }
            val normalized = normalize(genres)
            if (normalized.isEmpty()) continue
            catalog.updateGenres(track.id, normalized)
            filled++
            if (filled % SNAPSHOT_EVERY == 0) replaceSnapshot()
        }
        return filled
    }

    /**
     * 처음 보는 장르만 상위 장르를 조회하고, 새로 나온 상위 장르도 따라 올라간다.
     * 곡 장르뿐 아니라 저장된 상위 장르 중 아직 조회하지 못한 것도 다시 조회한다(지난 실행에서 실패한 경우).
     */
    private fun saveNewGenreParents() {
        val stored = catalog.genreParents()
        val known = stored.keys.toMutableSet()
        val candidates = catalog.loadAll().flatMap { it.genres } + stored.values.flatten()
        val queue = ArrayDeque(candidates.distinct().filter { it !in known })
        known += queue
        while (queue.isNotEmpty()) {
            val genre = queue.removeFirst()
            val parents = try {
                normalize(genreSource.parentGenres(genre))
            } catch (e: RuntimeException) {
                continue
            }
            catalog.saveGenreParents(genre, parents)
            parents.filter(known::add).forEach(queue::addLast)
        }
    }

    private fun refreshPopularity() {
        val today = LocalDate.now(clock)
        val since = PopularityCalculator.weekOf(today).minusWeeks(POPULARITY_WEEKS - 1L)
        val popularity = PopularityCalculator.calculate(catalog.ranksSince(since), today, POPULARITY_WEEKS)
        val changed = catalog.loadAll().mapNotNull { track ->
            val next = popularity[track.id] ?: 0.0
            if (next == track.popularity) null else track.copy(popularity = next)
        }
        if (changed.isNotEmpty()) catalog.upsert(changed)
    }

    private fun normalize(genres: Set<String>): Set<String> =
        genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()

    private fun normalizeIsrc(isrc: String?): String? = isrc?.trim()?.uppercase(Locale.ROOT)?.ifEmpty { null }

    private companion object {
        const val POPULARITY_WEEKS = 12
        const val SNAPSHOT_EVERY = 500
    }
}
