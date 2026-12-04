package com.musicsearch.back.domain.recommendation

import kotlin.math.abs
import kotlin.math.sqrt

/**
 * 부호를 고정한 Classical MDS 2D 투영 (REC-001-B). 외부 수치 라이브러리 없이 거듭제곱법으로 상위 고유벡터 2개를 구한다.
 *
 * 시작 벡터, 반복 횟수, 부호 규칙이 모두 고정이라 같은 거리 행렬이면 좌표가 비트 단위로 같다.
 */
object ClassicalMds {
    private const val MAX_ITERATIONS = 2_000
    private const val TOLERANCE = 1e-12

    /** @param distances 대칭 거리 행렬 (대각 0) @return 행마다 (x, y). 정규화하지 않은 값 */
    fun project(distances: Array<DoubleArray>): List<Pair<Double, Double>> {
        val n = distances.size
        if (n == 0) return emptyList()
        val b = doubleCentered(distances)
        val first = topEigen(b)
        deflate(b, first)
        val second = topEigen(b)
        val xs = first.coordinates()
        val ys = second.coordinates()
        return List(n) { xs[it] to ys[it] }
    }

    private class Eigen(val value: Double, val vector: DoubleArray) {
        fun coordinates(): DoubleArray {
            val scale = sqrt(value.coerceAtLeast(0.0))
            return fixSign(DoubleArray(vector.size) { vector[it] * scale })
        }
    }

    /** B = -1/2 · J · D² · J */
    private fun doubleCentered(d: Array<DoubleArray>): Array<DoubleArray> {
        val n = d.size
        val sq = Array(n) { i -> DoubleArray(n) { j -> d[i][j] * d[i][j] } }
        val rowMean = DoubleArray(n) { i -> sq[i].average() }
        val total = rowMean.average()
        return Array(n) { i -> DoubleArray(n) { j -> -0.5 * (sq[i][j] - rowMean[i] - rowMean[j] + total) } }
    }

    /**
     * 가장 큰 고윳값(대수적)의 고유쌍. 음의 고윳값이 절댓값으로 이기지 않게 Gershgorin 상한만큼 대각을 올려 반복한다.
     */
    private fun topEigen(b: Array<DoubleArray>): Eigen {
        val n = b.size
        val shift = b.maxOf { row -> row.sumOf(::abs) }
        var v = normalized(DoubleArray(n) { (it + 1).toDouble() })
        repeat(MAX_ITERATIONS) {
            val next = normalized(DoubleArray(n) { i -> dot(b[i], v) + shift * v[i] })
            val delta = next.indices.maxOf { abs(next[it] - v[it]) }
            v = next
            if (delta < TOLERANCE) return Eigen(rayleigh(b, v), v)
        }
        return Eigen(rayleigh(b, v), v)
    }

    private fun deflate(b: Array<DoubleArray>, eigen: Eigen) {
        val v = eigen.vector
        for (i in b.indices) for (j in b.indices) b[i][j] -= eigen.value * v[i] * v[j]
    }

    private fun rayleigh(b: Array<DoubleArray>, v: DoubleArray): Double = v.indices.sumOf { i -> v[i] * dot(b[i], v) }

    private fun dot(a: DoubleArray, b: DoubleArray): Double = a.indices.sumOf { a[it] * b[it] }

    private fun normalized(v: DoubleArray): DoubleArray {
        val norm = sqrt(dot(v, v))
        return if (norm == 0.0) v else DoubleArray(v.size) { v[it] / norm }
    }

    /** 절댓값이 가장 큰 성분(같으면 앞 행)이 양수가 되게 축 방향을 고정한다 */
    private fun fixSign(axis: DoubleArray): DoubleArray {
        val pivot = axis.indices.maxByOrNull { abs(axis[it]) } ?: return axis
        return if (axis[pivot] < 0) DoubleArray(axis.size) { -axis[it] } else axis
    }
}
