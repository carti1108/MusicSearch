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

    fun lastRefreshedAt(): Instant?

    fun markRefreshed(at: Instant)
}
