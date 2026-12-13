package com.musicsearch.back.domain.recommendation

import kotlin.math.hypot
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class TsneTests {

    /** 0~4와 5~9가 각각 한 덩어리: 안쪽 거리 0.1, 바깥 거리 1.0 */
    private val twoClusters = Array(10) { i -> DoubleArray(10) { j -> if (i == j) 0.0 else if (i / 5 == j / 5) 0.1 else 1.0 } }

    private fun List<Pair<Double, Double>>.distance(a: Int, b: Int) = hypot(this[a].first - this[b].first, this[a].second - this[b].second)

    @Test
    fun `같은거리행렬일때_좌표를구하면_매번비트단위로같은지`() {
        // when
        val first = Tsne.project(twoClusters)
        val second = Tsne.project(twoClusters)

        // then
        assertEquals(first, second)
    }

    @Test
    fun `두덩어리로나뉜거리일때_좌표를구하면_같은덩어리끼리더가까운지`() {
        // when
        val points = Tsne.project(twoClusters)

        // then
        val pairs = (0 until 10).flatMap { i -> (i + 1 until 10).map { j -> i to j } }
        val inside = pairs.filter { (i, j) -> i / 5 == j / 5 }.maxOf { (i, j) -> points.distance(i, j) }
        val across = pairs.filter { (i, j) -> i / 5 != j / 5 }.minOf { (i, j) -> points.distance(i, j) }
        assertTrue(inside < across, "덩어리 안 최대 $inside, 덩어리 사이 최소 $across")
    }

    @Test
    fun `점이하나이하일때_좌표를구하면_빈목록이거나원점인지`() {
        // when / then
        assertEquals(emptyList(), Tsne.project(emptyArray()))
        assertEquals(listOf(0.0 to 0.0), Tsne.project(arrayOf(doubleArrayOf(0.0))))
    }
}
