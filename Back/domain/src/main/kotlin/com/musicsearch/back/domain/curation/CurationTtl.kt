package com.musicsearch.back.domain.curation

import java.time.Duration

/** 추천 결과 캐시 TTL (WTR-006). 날씨와 디깅이 같은 규칙을 쓴다 */
object CurationTtl {
    val DEFAULT: Duration = Duration.ofMinutes(30)
    val DEGRADED: Duration = Duration.ofMinutes(5)

    /** 어댑터가 있는데 한 곡도 보강되지 않은 결과(외부 장애)는 짧게 캐시한다 (WTR-006, WTR-011) */
    fun of(result: TrackEnrichment.Result): Duration = if (result.degraded) DEGRADED else DEFAULT
}
