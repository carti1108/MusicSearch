package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.weather.WeatherCondition
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals

class LastFmTagMapperTests {

    @ParameterizedTest(name = "{0}")
    @EnumSource(WeatherCondition::class)
    fun `각 날씨는 WTR-004 풀 안의 태그만 고르고 풀 전체를 사용한다`(condition: WeatherCondition) {
        val mapper = LastFmTagMapper(Random(42))

        val drawn = (1..300).map { mapper.map(condition) }.toSet()

        assertEquals(policyPool(condition), drawn)
    }

    @Test
    fun `같은 시드면 같은 순서로 태그를 고른다`() {
        val first = LastFmTagMapper(Random(7))
        val second = LastFmTagMapper(Random(7))

        val a = (1..20).map { first.map(WeatherCondition.CLEAR) }
        val b = (1..20).map { second.map(WeatherCondition.CLEAR) }

        assertEquals(a, b)
    }

    // 기대값은 정책 WTR-004 표를 그대로 옮긴 것이다. 코드의 상수를 재사용하지 않는다 (테스트가 명세 역할)
    private fun policyPool(condition: WeatherCondition): Set<String> = when (condition) {
        WeatherCondition.CLEAR -> setOf("pop", "dance", "summer", "happy", "driving")
        WeatherCondition.RAIN, WeatherCondition.DRIZZLE -> setOf("jazz", "blues", "lofi", "piano", "sad")
        WeatherCondition.CLOUDS -> setOf("indie", "chill", "acoustic", "r-n-b")
        WeatherCondition.SNOW -> setOf("acoustic", "classical", "warm", "winter")
        WeatherCondition.THUNDERSTORM -> setOf("rock", "metal", "dark ambient", "storm")
        WeatherCondition.ATMOSPHERE -> setOf("dream pop", "shoegaze", "ambient", "electronic")
        WeatherCondition.UNKNOWN -> setOf("pop")
    }
}
