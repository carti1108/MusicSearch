package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.weather.WeatherCondition
import org.springframework.stereotype.Component
import kotlin.random.Random

/**
 * 날씨 상태를 Last.fm 무드 태그로 바꾼다 (WTR-004). 태그는 Last.fm만의 개념이라 어댑터 안에 둔다 (ADR-0002).
 *
 * 무작위 선택에 쓰는 [Random]을 주입받아, 테스트에서는 고정 시드로 결과를 재현한다.
 */
@Component
class LastFmTagMapper internal constructor(
    private val random: Random,
) {
    constructor() : this(Random.Default)

    fun map(condition: WeatherCondition): String = poolOf(condition).random(random)

    // when을 쓰면 날씨 종류가 늘어날 때 빠진 매핑을 컴파일러가 잡아 준다
    private fun poolOf(condition: WeatherCondition): List<String> = when (condition) {
        WeatherCondition.CLEAR -> listOf("pop", "dance", "summer", "happy", "driving")
        WeatherCondition.RAIN, WeatherCondition.DRIZZLE -> listOf("jazz", "blues", "lofi", "piano", "sad")
        WeatherCondition.CLOUDS -> listOf("indie", "chill", "acoustic", "r-n-b")
        WeatherCondition.SNOW -> listOf("acoustic", "classical", "warm", "winter")
        WeatherCondition.THUNDERSTORM -> listOf("rock", "metal", "dark ambient", "storm")
        WeatherCondition.ATMOSPHERE -> listOf("dream pop", "shoegaze", "ambient", "electronic")
        WeatherCondition.UNKNOWN -> listOf("pop")
    }
}
