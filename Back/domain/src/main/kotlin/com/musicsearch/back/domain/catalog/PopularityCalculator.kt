package com.musicsearch.back.domain.catalog

import java.time.DayOfWeek
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.time.temporal.TemporalAdjusters
import kotlin.math.pow

/**
 * 차트 순위 기록 → 0~1 인기도 (REC-001-B).
 *
 * 순위 하나의 점수 = (1 − (rank − 1) / 그 차트의 최하위 순위) × 0.85^(몇 주 전).
 * 곡별로 더한 뒤 최댓값으로 나눈다. 순위 기록이 없는 곡은 결과 맵에 없다(= 0).
 */
object PopularityCalculator {
    private const val WEEKLY_DECAY = 0.85

    fun calculate(ranks: List<ChartRank>, today: LocalDate, weeks: Int = 12): Map<String, Double> {
        val thisWeek = weekOf(today)
        val recent = ranks.filter { ChronoUnit.WEEKS.between(it.week, thisWeek) in 0 until weeks }
        val maxRankByChart = recent.groupBy { it.country to it.week }.mapValues { (_, chart) -> chart.maxOf { it.rank } }

        val totals = recent.groupBy { it.trackId }.mapValues { (_, trackRanks) ->
            trackRanks.sumOf {
                val maxRank = maxRankByChart.getValue(it.country to it.week)
                val weeksAgo = ChronoUnit.WEEKS.between(it.week, thisWeek).toInt()
                (1 - (it.rank - 1).toDouble() / maxRank) * WEEKLY_DECAY.pow(weeksAgo)
            }
        }
        val max = totals.values.maxOrNull() ?: return emptyMap()
        return totals.mapValues { it.value / max }
    }

    /** 순위 기록의 주 키 (그 주 월요일) */
    fun weekOf(date: LocalDate): LocalDate = date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY))
}
