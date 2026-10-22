package com.musicsearch.back.domain.curation

import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.CsvSource
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class GridCoordinateTests {

    @ParameterizedTest(name = "({0}, {1}) -> {2}")
    @CsvSource(
        "37.5665, 126.978, 37.57:126.98",
        "37.564, 126.974, 37.56:126.97",
        "37.565, 126.975, 37.57:126.98", // 정확히 .5는 올림 (십진 기준이라 37.56499... 문제가 없다)
        "-37.565, -126.975, -37.57:-126.98", // 음수도 0에서 먼 쪽으로 대칭
        "37.5, 127, 37.50:127.00", // 표기는 항상 2자리
        "-0.001, -0.004, 0.00:0.00", // -0.00은 0.00으로 통일
        "0.004, 0.005, 0.00:0.01",
        "90, 180, 90.00:180.00", // 경계 포함
        "-90, -180, -90.00:-180.00",
    )
    fun `격자화와 키 표기는 WTR-006 규칙을 따른다`(latitude: Double, longitude: Double, expected: String) {
        assertEquals(expected, GridCoordinate.of(latitude, longitude).cacheKey())
    }

    @ParameterizedTest(name = "({0}, {1})")
    @CsvSource(
        "90.0001, 0",
        "-90.0001, 0",
        "0, 180.0001",
        "0, -180.0001",
    )
    fun `범위를 벗어나면 InvalidCoordinateException`(latitude: Double, longitude: Double) {
        assertFailsWith<InvalidCoordinateException> { GridCoordinate.of(latitude, longitude) }
    }

    @Test
    fun `NaN과 무한대도 범위 위반이다`() {
        val invalid = listOf(Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY)

        invalid.forEach { value ->
            assertFailsWith<InvalidCoordinateException> { GridCoordinate.of(value, 0.0) }
            assertFailsWith<InvalidCoordinateException> { GridCoordinate.of(0.0, value) }
        }
    }

    @Test
    fun `같은 격자에 속하면 같은 좌표다`() {
        val a = GridCoordinate.of(37.5665, 126.978)
        val b = GridCoordinate.of(37.5701, 126.9849)

        assertEquals(a, b)
        assertEquals(a.hashCode(), b.hashCode())
    }

    @Test
    fun `외부 API에 넘기는 값도 격자 좌표다`() {
        val coordinate = GridCoordinate.of(37.5665, 126.978)

        assertEquals(37.57, coordinate.latitudeValue)
        assertEquals(126.98, coordinate.longitudeValue)
    }
}
