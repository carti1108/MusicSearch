package com.musicsearch.back.weather

import com.fasterxml.jackson.annotation.JsonValue

/** OpenWeatherMap Condition ID를 8종으로 분류한 상태 (WTR-003) */
enum class WeatherCondition {
    THUNDERSTORM,
    DRIZZLE,
    RAIN,
    SNOW,
    ATMOSPHERE,
    CLEAR,
    CLOUDS,
    UNKNOWN,
    ;

    /** 응답 JSON에서는 소문자로 내려간다 (예: "thunderstorm") */
    @JsonValue
    fun toJson(): String = name.lowercase()

    companion object {
        fun fromId(id: Int): WeatherCondition = when (id) {
            in 200..232 -> THUNDERSTORM
            in 300..321 -> DRIZZLE
            in 500..531 -> RAIN
            in 600..622 -> SNOW
            in 701..781 -> ATMOSPHERE
            800 -> CLEAR
            in 801..804 -> CLOUDS
            else -> UNKNOWN
        }
    }
}
