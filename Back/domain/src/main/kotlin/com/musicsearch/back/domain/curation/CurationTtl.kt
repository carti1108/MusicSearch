package com.musicsearch.back.domain.curation

import java.time.Duration

/** 추천 결과 캐시 TTL (WTR-006). 날씨와 디깅이 같은 규칙을 쓴다 */
object CurationTtl {
    val DEFAULT: Duration = Duration.ofMinutes(30)
    val DEGRADED: Duration = Duration.ofMinutes(5)

    /** 보강이 한 곡도 되지 않은 결과(Spotify 장애)는 짧게 캐시한다 (WTR-006, WTR-011) */
    fun of(picked: EnrichedPick.Picked): Duration = if (picked.degraded) DEGRADED else DEFAULT
}
