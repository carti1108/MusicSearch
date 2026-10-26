package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.SparseVector
import com.musicsearch.back.domain.recommendation.WeatherMoodMapper
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import java.time.LocalTime

/**
 * `weather-mood.json`: 날씨 상태별 무드, 기온 구간 무드, 시간대 무드 (WTR-004).
 *
 * 기온 구간은 `below`(미만) 또는 `atLeast`(이상) 하나를 쓴다. 시간대는 `from` 포함 `to` 미만이고 자정을 넘을 수 있다.
 */
data class WeatherMoodTable(
    val conditions: Map<String, Map<String, Double>>,
    val temperature: List<TemperatureRule> = emptyList(),
    val timeOfDay: List<TimeOfDayRule> = emptyList(),
) {
    data class TemperatureRule(val below: Double? = null, val atLeast: Double? = null, val mood: Map<String, Double>)

    data class TimeOfDayRule(val from: String, val to: String, val mood: Map<String, Double>)
}

/** 날씨 무드 = 상태 무드 + 해당 기온 구간 무드 + 해당 시간대 무드의 합 (WTR-004, REC-001-C) */
class RuleWeatherMoodMapper(table: WeatherMoodTable, moods: Set<String>) : WeatherMoodMapper {
    private class TimeRange(val from: LocalTime, val to: LocalTime, val mood: SparseVector) {
        fun contains(time: LocalTime): Boolean =
            if (from <= to) time >= from && time < to else time >= from || time < to
    }

    private val byCondition: Map<WeatherCondition, SparseVector>
    private val temperatureRules: List<Pair<(Double) -> Boolean, SparseVector>>
    private val timeRanges: List<TimeRange>

    init {
        val missing = WeatherCondition.entries.map { it.name } - table.conditions.keys
        check(missing.isEmpty()) { "weather-mood: 날씨 상태 누락 $missing" }
        val allMoods = table.conditions.values + table.temperature.map { it.mood } + table.timeOfDay.map { it.mood }
        val unknownMoods = allMoods.flatMap { it.keys }.toSet() - moods
        check(unknownMoods.isEmpty()) { "weather-mood: moods에 없는 무드 $unknownMoods" }

        byCondition = WeatherCondition.entries.associateWith { SparseVector(table.conditions.getValue(it.name)) }
        temperatureRules = table.temperature.map { rule ->
            val below = rule.below
            val atLeast = rule.atLeast
            check((below == null) != (atLeast == null)) { "weather-mood: 기온 구간은 below나 atLeast 하나만 ($rule)" }
            val matches: (Double) -> Boolean = if (below != null) { t -> t < below } else { t -> t >= atLeast!! }
            matches to SparseVector(rule.mood)
        }
        timeRanges = table.timeOfDay.map { TimeRange(LocalTime.parse(it.from), LocalTime.parse(it.to), SparseVector(it.mood)) }
    }

    override fun moodOf(weather: Weather, localTime: LocalTime): SparseVector {
        val temperatureMoods = temperatureRules.filter { (matches, _) -> matches(weather.temperature) }.map { it.second }
        val timeMoods = timeRanges.filter { it.contains(localTime) }.map { it.mood }
        return (temperatureMoods + timeMoods).fold(byCondition.getValue(weather.condition), SparseVector::plus)
    }
}
