package com.musicsearch.back.weather

import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.CsvSource
import kotlin.test.Test
import kotlin.test.assertEquals

class WeatherConditionTests {

    @ParameterizedTest(name = "ID {0} -> {1}")
    @CsvSource(
        "199, UNKNOWN",
        "200, THUNDERSTORM",
        "232, THUNDERSTORM",
        "233, UNKNOWN",
        "299, UNKNOWN",
        "300, DRIZZLE",
        "321, DRIZZLE",
        "322, UNKNOWN",
        "500, RAIN",
        "531, RAIN",
        "532, UNKNOWN",
        "600, SNOW",
        "622, SNOW",
        "623, UNKNOWN",
        "700, UNKNOWN",
        "701, ATMOSPHERE",
        "781, ATMOSPHERE",
        "782, UNKNOWN",
        "800, CLEAR",
        "801, CLOUDS",
        "804, CLOUDS",
        "805, UNKNOWN",
        "0, UNKNOWN",
        "-1, UNKNOWN",
    )
    fun `Condition ID를 WTR-003 범위로 분류한다`(id: Int, expected: WeatherCondition) {
        assertEquals(expected, WeatherCondition.fromId(id))
    }

    @Test
    fun `JSON 값은 소문자로 내려간다`() {
        assertEquals("thunderstorm", WeatherCondition.THUNDERSTORM.toJson())
        assertEquals("unknown", WeatherCondition.UNKNOWN.toJson())
    }
}
