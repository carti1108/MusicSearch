package com.musicsearch.back.domain.catalog

import java.time.LocalDate
import kotlin.math.pow
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class PopularityCalculatorTests {

    private val today = LocalDate.of(2026, 10, 25)
    private val thisWeek = LocalDate.of(2026, 10, 19)

    @Test
    fun `최근 주 1위는 1점이고 순위 기록이 없으면 맵에 없다`() {
        val result = PopularityCalculator.calculate(
            listOf(ChartRank("a", "us", thisWeek, 1), ChartRank("b", "us", thisWeek, 100)),
            today,
        )
        assertEquals(1.0, result.getValue("a"), 1e-9)
        assertEquals(0.01, result.getValue("b"), 1e-9)
        assertFalse("c" in result)
    }

    @Test
    fun `오래된 주의 순위일수록 작게 반영된다`() {
        val result = PopularityCalculator.calculate(
            listOf(
                ChartRank("recent", "us", thisWeek, 1),
                ChartRank("old", "us", thisWeek.minusWeeks(4), 1),
            ),
            today,
        )
        assertEquals(1.0, result.getValue("recent"), 1e-9)
        assertEquals(0.85.pow(4), result.getValue("old"), 1e-9)
    }

    @Test
    fun `여러 국가의 순위는 더한 뒤 최댓값으로 나눈다`() {
        val result = PopularityCalculator.calculate(
            listOf(ChartRank("a", "us", thisWeek, 1), ChartRank("a", "gb", thisWeek, 1), ChartRank("b", "us", thisWeek, 1)),
            today,
        )
        assertEquals(1.0, result.getValue("a"), 1e-9)
        assertEquals(0.5, result.getValue("b"), 1e-9)
    }

    @Test
    fun `기간 밖의 순위는 반영하지 않는다`() {
        val result = PopularityCalculator.calculate(listOf(ChartRank("a", "us", thisWeek.minusWeeks(12), 1)), today, weeks = 12)
        assertTrue(result.isEmpty())
    }
}
