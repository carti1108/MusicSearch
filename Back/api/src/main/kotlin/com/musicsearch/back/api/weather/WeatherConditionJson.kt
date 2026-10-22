package com.musicsearch.back.api.weather

import com.musicsearch.back.domain.weather.WeatherCondition

/** 응답 JSON의 날씨 상태 표기 (WTR-003: 소문자, 예 "thunderstorm"). 도메인 모델은 JSON 표기를 모른다 (ADR-0002) */
fun WeatherCondition.toApiValue(): String = name.lowercase()
