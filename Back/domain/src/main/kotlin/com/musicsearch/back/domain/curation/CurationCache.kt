package com.musicsearch.back.domain.curation

import java.time.Duration

/**
 * 추천 결과 캐시 포트 (ADR-0002, WTR-006). 구현체(어댑터)는 infrastructure 모듈에 있다.
 *
 * 약속: 캐시는 성능용 장치이므로 예외를 던지지 않는다 (fail-open).
 * 캐시를 쓸 수 없으면 조회는 null(Miss)을 돌려주고, 저장은 조용히 무시한다.
 */
interface CurationCache {
    fun get(coordinate: GridCoordinate): WeatherCuration?

    fun put(coordinate: GridCoordinate, curation: WeatherCuration, ttl: Duration)
}
