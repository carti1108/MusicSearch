package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.TrackKey
import java.time.Clock
import java.time.Duration
import java.time.LocalDate
import java.util.Locale

/**
 * 카탈로그 수집 (REC-001 3절).
 *
 * 수집원에서 곡 받기 → 곡이 아닌 제목 빼기([TrackTitleRules]) → 같은 곡 병합·저장(장르는 수집원이 준 장르, 표시 제목은 가장 깔끔한 제목)
 * → 차트 순위 기록 → 인기도 갱신 → 새 스냅샷으로 교체(직접 지정 장르는 스냅샷에서 덮어씀) → 수집 시각 기록.
 *
 * 인기도(REC-001-B)는 차트 인기도와, 가수별 검색 순서로 정한 값([rankPopularityTop]에서 [rankPopularityBottom]까지 선형) 중 큰 값이다.
 * 검색 순서는 이번 수집에서 받은 곡에만 있으므로, 수집원이 하나라도 실패한 실행에서는 이번에 못 받은 곡의 검색 순서 몫을 지우지 않는다.
 * 수집원 하나가 실패해도 나머지는 진행한다. 동시 실행 방지는 호출하는 쪽(스케줄러)이 한다.
 */
class RefreshCatalogUseCase(
    private val sources: List<TrackSource>,
    private val catalog: TrackCatalog,
    private val reloader: CatalogSnapshotReloader,
    private val clock: Clock,
    private val rankPopularityTop: Double = 0.6,
    private val rankPopularityBottom: Double = 0.1,
) {

    /** @property notSongs 곡이 아닌 제목이라 뺀 수 */
    data class RefreshReport(val added: Int, val updated: Int, val failedSources: List<String>, val notSongs: Int = 0)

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
        val (notSongs, songs) = sourced.partition { TrackTitleRules.isNotSong(it.title) }

        val merge = mergeIntoCatalog(songs)
        refreshPopularity(merge.rankPopularity, keepUnseenRank = failedSources.isNotEmpty())
        reloader.reload()

        val allSourcesFailed = sources.isNotEmpty() && failedSources.size == sources.size
        if (!allSourcesFailed) catalog.markRefreshed(clock.instant())
        return RefreshReport(merge.added, merge.updated, failedSources, notSongs.size)
    }

    /** 마지막 수집이 [maxAge]보다 오래됐거나 기록이 없으면 true */
    fun isStale(maxAge: Duration): Boolean {
        val last = catalog.lastRefreshedAt() ?: return true
        return Duration.between(last, clock.instant()) > maxAge
    }

    private class MergeResult(val added: Int, val updated: Int, val rankPopularity: Map<String, Double>)

    /**
     * 같은 곡 (WTR-010): ISRC가 같으면 같은 곡. ISRC로 못 찾으면 정규화 키가 같은 곡이되, 둘 다 ISRC가 있으면서 다르면 다른 곡.
     * 비어 있는 ISRC·발매일만 채우고, 표시 제목은 [cleaner]로 고른다.
     * 장르: 가수별 검색([SourcedTrack.artistRank]가 있는 곡)으로 받았으면 그 장르(가수 사전 포함)에 이번에 받은 다른 장르를 더한 값으로 바꾼다.
     * 차트로만 받았으면 저장된 장르에 받은 장르를 더한다(가수 검색이 실패한 실행에서 사전 장르가 지워지지 않게).
     */
    private fun mergeIntoCatalog(sourced: List<SourcedTrack>): MergeResult {
        val existing = catalog.loadAll()
        val existingIds = existing.map { it.id }.toSet()
        val byId = existing.associateBy { it.id }.toMutableMap()
        val idByIsrc = existing.mapNotNull { t -> t.isrc?.let { it to t.id } }.toMap().toMutableMap()
        val idByKey = existing.associate { it.key to it.id }.toMutableMap()
        val touched = linkedSetOf<String>()
        val searchGenres = mutableMapOf<String, Set<String>>()
        val otherGenres = mutableMapOf<String, Set<String>>()
        val ranks = mutableListOf<ChartRank>()
        val rankPopularity = mutableMapOf<String, Double>()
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
            val genres = if (item.artistRank != null) searchGenres else otherGenres
            genres.merge(merged.id, normalize(item.sourceGenres), Set<String>::plus)
            item.chart?.let { ranks += ChartRank(merged.id, it.country, week, it.rank) }
            item.artistRank?.let { rankPopularity.merge(merged.id, popularityOf(it), ::maxOf) }
        }

        catalog.upsert(
            touched.map { id ->
                val track = byId.getValue(id)
                val base = searchGenres[id] ?: track.genres
                track.copy(genres = base + otherGenres[id].orEmpty())
            },
        )
        catalog.recordRanks(ranks)
        val added = touched.count { it !in existingIds }
        return MergeResult(added, touched.size - added, rankPopularity)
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
        albumId = item.albumId,
        albumTitle = item.albumTitle,
    )

    /** 이미 있는 값은 유지하고 빈 값만 채운다. 앨범은 id와 제목을 한 쌍으로 다룬다 (REC-001 같은 곡 판정) */
    private fun CatalogTrack.fillFrom(item: SourcedTrack): CatalogTrack {
        val keepAlbum = albumId != null
        return copy(
            isrc = isrc ?: item.isrc,
            releaseDate = releaseDate ?: item.releaseDate,
            title = cleaner(title, item.title.trim()),
            albumId = if (keepAlbum) albumId else item.albumId,
            albumTitle = if (keepAlbum) albumTitle else item.albumTitle,
        )
    }

    /** 괄호·` - ` 꼬리가 없는 제목 → 더 짧은 제목. 같으면 지금 제목을 유지한다 (REC-001 같은 곡 판정) */
    private fun cleaner(current: String, candidate: String): String {
        val currentTail = TrackTitleRules.hasVersionTail(current)
        val candidateTail = TrackTitleRules.hasVersionTail(candidate)
        return when {
            currentTail != candidateTail -> if (candidateTail) current else candidate
            candidate.length < current.length -> candidate
            else -> current
        }
    }

    private fun popularityOf(rank: ArtistRank): Double {
        if (rank.of <= 1) return rankPopularityTop
        val position = (rank.rank - 1).toDouble() / (rank.of - 1)
        return rankPopularityTop - (rankPopularityTop - rankPopularityBottom) * position.coerceIn(0.0, 1.0)
    }

    /** @param keepUnseenRank true면 이번에 검색 순서를 못 받은 곡은 저장된 인기도 중 검색 순서 몫(최대 [rankPopularityTop])을 남긴다 */
    private fun refreshPopularity(rankPopularity: Map<String, Double>, keepUnseenRank: Boolean) {
        val today = LocalDate.now(clock)
        val since = PopularityCalculator.weekOf(today).minusWeeks(POPULARITY_WEEKS - 1L)
        val popularity = PopularityCalculator.calculate(catalog.ranksSince(since), today, POPULARITY_WEEKS)
        val changed = catalog.loadAll().mapNotNull { track ->
            val rank = rankPopularity[track.id] ?: if (keepUnseenRank) minOf(track.popularity, rankPopularityTop) else 0.0
            val next = maxOf(popularity[track.id] ?: 0.0, rank)
            if (next == track.popularity) null else track.copy(popularity = next)
        }
        if (changed.isNotEmpty()) catalog.upsert(changed)
    }

    private fun normalize(genres: Set<String>): Set<String> =
        genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()

    private fun normalizeIsrc(isrc: String?): String? = isrc?.trim()?.uppercase(Locale.ROOT)?.ifEmpty { null }

    private companion object {
        const val POPULARITY_WEEKS = 12
    }
}
