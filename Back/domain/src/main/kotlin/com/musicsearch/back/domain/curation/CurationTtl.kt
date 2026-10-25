package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.Track
import java.time.Duration

/** 추천 결과 캐시 TTL (WTR-006). 날씨와 디깅이 같은 규칙을 쓴다 */
object CurationTtl {
    val DEFAULT: Duration = Duration.ofMinutes(30)
    val DEGRADED: Duration = Duration.ofMinutes(5)

    // 보강 결과가 원본과 달라진 곡이 하나도 없으면 보강이 전부 실패한 것으로 본다 (WTR-006, WTR-011)
    fun of(recommended: List<Track>, enriched: List<Track>): Duration {
        val enrichedCount = recommended.zip(enriched).count { (original, result) -> original != result }
        return if (enrichedCount == 0) DEGRADED else DEFAULT
    }
}
