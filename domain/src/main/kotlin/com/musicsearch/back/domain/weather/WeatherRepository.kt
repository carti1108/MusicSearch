package com.musicsearch.back.domain.weather

import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * 현재 날씨 조회 포트 (ADR-0002). 구현체(어댑터)는 infrastructure 모듈에 있다.
 * 좌표는 이미 격자화된 값을 받는다 (WTR-006).
 *
 * @throws SourceUnavailableException 날씨 데이터를 가져올 수 없을 때 (WTR-007, COM-006)
 */
interface WeatherRepository {
    fun fetchCurrentWeather(latitude: Double, longitude: Double): Weather
}
