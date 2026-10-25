package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceUnavailableException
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
 * 수집원에서 곡 받기 → 같은 곡 병합·저장 → 차트 순위 기록 → 장르 없는 곡에 장르 채우기
 * → 처음 보는 장르의 상위 장르 저장 → 인기도 갱신 → 새 스냅샷으로 교체 → 수집 시각 기록.
 *
 * 수집원 하나나 곡 하나가 실패해도 나머지는 진행한다. 장르를 못 받은 곡은 다음 실행에서 다시 조회한다.
 * 동시 실행 방지는 호출하는 쪽(스케줄러)이 한다.
 */
class RefreshCatalogUseCase(
    private val sources: List<TrackSource>,
    private val genreSource: GenreSource,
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

        val merge = mergeIntoCatalog(sourced)
        val genresFilled = fillMissingGenres(merge.sourceGenres)
        saveNewGenreParents()
        refreshPopularity()
        snapshots.replace(CatalogSnapshot(catalog.loadAll(), vectorizer))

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

    /** 같은 곡: ISRC가 같거나, ISRC로 못 찾으면 정규화 키가 같으면 (WTR-010). 비어 있는 ISRC·발매일만 채운다 */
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
            val id = item.isrc?.let(idByIsrc::get) ?: idByKey[key]
            val merged = id?.let { byId.getValue(it).fillFrom(item) } ?: newTrack(item, key)
            byId[merged.id] = merged
            idByKey[key] = merged.id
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

    /** 곡 장르 → 아티스트 장르 → 수집원 장르. 한 곡의 조회 실패는 그 곡만 건너뛴다 */
    private fun fillMissingGenres(sourceGenres: Map<String, Set<String>>): Int {
        val artistGenres = mutableMapOf<String, Set<String>>()
        var filled = 0
        for (track in catalog.tracksWithoutGenres(Int.MAX_VALUE)) {
            val genres = try {
                genreSource.recordingGenres(track.isrc, track.title, track.artist).ifEmpty {
                    artistGenres.getOrPut(track.artistKey) { genreSource.artistGenres(track.artist) }
                }.ifEmpty { sourceGenres[track.id].orEmpty() }
            } catch (e: SourceUnavailableException) {
                continue
            }
            val normalized = normalize(genres)
            if (normalized.isEmpty()) continue
            catalog.updateGenres(track.id, normalized)
            filled++
        }
        return filled
    }

    /** 처음 보는 장르만 상위 장르를 조회하고, 새로 나온 상위 장르도 따라 올라간다. 실패한 장르는 다음 실행에서 다시 */
    private fun saveNewGenreParents() {
        val known = catalog.genreParents().keys.toMutableSet()
        val queue = ArrayDeque(catalog.loadAll().flatMap { it.genres }.distinct().filter { it !in known })
        known += queue
        while (queue.isNotEmpty()) {
            val genre = queue.removeFirst()
            val parents = try {
                normalize(genreSource.parentGenres(genre))
            } catch (e: SourceUnavailableException) {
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

    private companion object {
        const val POPULARITY_WEEKS = 12
    }
}
