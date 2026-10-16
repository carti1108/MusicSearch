package com.musicsearch.back.api.weather

import com.musicsearch.back.domain.weather.WeatherCondition
import kotlin.test.Test
import kotlin.test.assertEquals

class WeatherConditionJsonTests {

    @Test
    fun `JSON 값은 소문자로 내려간다`() {
        assertEquals("thunderstorm", WeatherCondition.THUNDERSTORM.toApiValue())
        assertEquals("unknown", WeatherCondition.UNKNOWN.toApiValue())
    }
}
