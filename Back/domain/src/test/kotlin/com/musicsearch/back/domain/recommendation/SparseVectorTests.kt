package com.musicsearch.back.domain.recommendation

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class SparseVectorTests {

    @Test
    fun `같은 방향 벡터의 코사인은 1이다`() =
        assertEquals(1.0, SparseVector(mapOf("a" to 1.0, "b" to 2.0)).cosine(SparseVector(mapOf("a" to 2.0, "b" to 4.0))), 1e-9)

    @Test
    fun `겹치는 칸이 없으면 0이다`() =
        assertEquals(0.0, SparseVector(mapOf("a" to 1.0)).cosine(SparseVector(mapOf("b" to 1.0))))

    @Test
    fun `0 벡터와의 코사인은 NaN이 아니라 0이다`() =
        assertEquals(0.0, SparseVector.EMPTY.cosine(SparseVector(mapOf("a" to 1.0))))

    @Test
    fun `0 이하 가중치는 생성 시 버린다`() {
        val vector = SparseVector(mapOf("a" to 0.0, "b" to -1.0, "c" to 0.5))
        assertEquals(mapOf("c" to 0.5), vector.weights)
        assertTrue(SparseVector(mapOf("a" to 0.0)).isZero())
    }

    @Test
    fun `더하기와 곱하기는 칸별로 계산한다`() {
        val sum = SparseVector(mapOf("a" to 1.0)) + SparseVector(mapOf("a" to 0.5, "b" to 1.0))
        assertEquals(mapOf("a" to 1.5, "b" to 1.0), sum.weights)
        assertEquals(mapOf("a" to 3.0, "b" to 2.0), sum.times(2.0).weights)
    }
}
