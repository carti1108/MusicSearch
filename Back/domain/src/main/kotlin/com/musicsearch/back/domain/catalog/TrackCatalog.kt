package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack
import java.time.Instant
import java.time.LocalDate

/** 주간 차트 순위 기록. [week]는 그 주 월요일 */
data class ChartRank(val trackId: String, val country: String, val week: LocalDate, val rank: Int)

/**
 * 카탈로그 저장소 포트 (REC-001 3절). 1차 구현은 SQLite 파일, 나중에 PostgreSQL로 교체할 수 있다(#13).
 */
interface TrackCatalog {
    fun loadAll(): List<CatalogTrack>

    /** 같은 id면 덮어쓴다 */
    fun upsert(tracks: List<CatalogTrack>)

    /** 같은 곡·국가·주의 순위는 한 번만 저장한다 */
    fun recordRanks(ranks: List<ChartRank>)

    fun ranksSince(week: LocalDate): List<ChartRank>

    /** 장르를 아직 받지 못한 곡. 다음 수집에서 다시 조회하는 데 쓴다 */
    fun tracksWithoutGenres(limit: Int): List<CatalogTrack>

    fun updateGenres(trackId: String, genres: Set<String>)

    /** 장르 → 상위 장르. 조회했지만 상위가 없는 장르는 빈 집합으로 들어 있다 */
    fun genreParents(): Map<String, Set<String>>

    fun saveGenreParents(genre: String, parents: Set<String>)

    fun lastRefreshedAt(): Instant?

    fun markRefreshed(at: Instant)
}
