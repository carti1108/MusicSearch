package com.musicsearch.back.infrastructure.weather

import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition

/** OpenWeatherMap `/data/2.5/weather` 응답 중 사용하는 필드만 선언한 외부 DTO */
internal data class OpenWeatherResponse(
    val weather: List<WeatherItem> = emptyList(),
    val main: Main,
    val name: String = "",
) {
    data class WeatherItem(
        val id: Int,
        val description: String = "",
        val icon: String = "",
    )

    data class Main(val temp: Double)

    fun toDomain(): Weather {
        // weather 배열이 비어있으면 ID 800(clear)으로 간주 (WTR-003 예외)
        val primary = weather.firstOrNull()
        return Weather(
            condition = WeatherCondition.fromId(primary?.id ?: CLEAR_ID),
            temperature = main.temp,
            cityName = name,
            description = primary?.description ?: "",
            iconCode = primary?.icon ?: "",
        )
    }

    private companion object {
        const val CLEAR_ID = 800
    }
}
