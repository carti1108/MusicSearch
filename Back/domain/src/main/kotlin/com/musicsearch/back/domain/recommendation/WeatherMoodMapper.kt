package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.weather.Weather
import java.time.LocalTime

/** 날씨 + 시각 → 무드 벡터 (WTR-004, REC-001-C). 1차 구현은 규칙 표, LLM은 대체 구현체로만 */
fun interface WeatherMoodMapper {
    fun moodOf(weather: Weather, localTime: LocalTime): SparseVector
}
