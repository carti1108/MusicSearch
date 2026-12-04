package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.SparseVector
import com.musicsearch.back.domain.recommendation.WeatherMoodMapper
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import java.time.LocalTime

/**
 * `weather-mood.json`: 날씨 상태별 무드, 기온 구간 무드, 시간대 무드 (WTR-004).
 *
 * 기온 구간은 `atLeast`(이상)와 `below`(미만) 중 하나 또는 둘 다(`atLeast` 이상 `below` 미만)를 쓴다.
 * 시간대는 `from` 포함 `to` 미만이고 자정을 넘을 수 있다. 기온·시간대 무드 값은 음수일 수 있다.
 */
data class WeatherMoodTable(
    val conditions: Map<String, Map<String, Double>>,
    val temperature: List<TemperatureRule> = emptyList(),
    val timeOfDay: List<TimeOfDayRule> = emptyList(),
) {
    data class TemperatureRule(val below: Double? = null, val atLeast: Double? = null, val mood: Map<String, Double>)

    data class TimeOfDayRule(val from: String, val to: String, val mood: Map<String, Double>)
}

/**
 * 날씨 무드 = 상태 무드 + 해당 기온 구간 무드 + 해당 시간대 무드의 합 (WTR-004, REC-001-C).
 * 음수가 다른 규칙의 양수를 깎을 수 있도록 숫자로 먼저 더하고, 0 이하인 무드는 벡터를 만들 때 빠진다(0으로 맞춤).
 */
class RuleWeatherMoodMapper(table: WeatherMoodTable, moods: Set<String>) : WeatherMoodMapper {
    private class TimeRange(val from: LocalTime, val to: LocalTime, val mood: Map<String, Double>) {
        fun contains(time: LocalTime): Boolean =
            if (from <= to) time >= from && time < to else time >= from || time < to
    }

    private val byCondition: Map<WeatherCondition, Map<String, Double>>
    private val temperatureRules: List<Pair<(Double) -> Boolean, Map<String, Double>>>
    private val timeRanges: List<TimeRange>

    init {
        val missing = WeatherCondition.entries.map { it.name } - table.conditions.keys
        check(missing.isEmpty()) { "weather-mood: 날씨 상태 누락 $missing" }
        val allMoods = table.conditions.values + table.temperature.map { it.mood } + table.timeOfDay.map { it.mood }
        val unknownMoods = allMoods.flatMap { it.keys }.toSet() - moods
        check(unknownMoods.isEmpty()) { "weather-mood: moods에 없는 무드 $unknownMoods" }

        byCondition = WeatherCondition.entries.associateWith { table.conditions.getValue(it.name) }
        temperatureRules = table.temperature.map { rule ->
            val below = rule.below
            val atLeast = rule.atLeast
            check(below != null || atLeast != null) { "weather-mood: 기온 구간에 below나 atLeast가 필요 ($rule)" }
            check(below == null || atLeast == null || atLeast < below) { "weather-mood: atLeast는 below보다 작아야 함 ($rule)" }
            val matches: (Double) -> Boolean = { t -> (atLeast == null || t >= atLeast) && (below == null || t < below) }
            matches to rule.mood
        }
        timeRanges = table.timeOfDay.map { TimeRange(LocalTime.parse(it.from), LocalTime.parse(it.to), it.mood) }
    }

    override fun moodOf(weather: Weather, localTime: LocalTime): SparseVector {
        val temperatureMoods = temperatureRules.filter { (matches, _) -> matches(weather.temperature) }.map { it.second }
        val timeMoods = timeRanges.filter { it.contains(localTime) }.map { it.mood }
        val sum = mutableMapOf<String, Double>()
        (listOf(byCondition.getValue(weather.condition)) + temperatureMoods + timeMoods)
            .forEach { mood -> mood.forEach { (key, value) -> sum.merge(key, value, Double::plus) } }
        return SparseVector(sum)
    }
}
