package com.musicsearch.back.domain.weather

/** 현재 날씨 (WTR-003 응답 필드). 온도는 섭씨 소수 값이며 정수 표기는 클라이언트가 한다. */
data class Weather(
    val condition: WeatherCondition,
    val temperature: Double,
    val cityName: String,
    val description: String,
    val iconCode: String,
)
