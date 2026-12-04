package com.musicsearch.back.domain.recommendation

import kotlin.math.sqrt

/**
 * 장르·무드 벡터 (REC-001-A). 0 이하 가중치는 생성 시 버리므로 [weights]에는 양수 칸만 있다.
 */
class SparseVector(weights: Map<String, Double>) {
    val weights: Map<String, Double> = weights.filterValues { it > 0.0 }

    private val norm: Double = sqrt(this.weights.values.sumOf { it * it })

    fun isZero(): Boolean = weights.isEmpty()

    /** 한쪽이 0 벡터면 NaN이 아니라 0.0 */
    fun cosine(other: SparseVector): Double {
        if (isZero() || other.isZero()) return 0.0
        val (small, large) = if (weights.size <= other.weights.size) this to other else other to this
        val dot = small.weights.entries.sumOf { (key, value) -> value * (large.weights[key] ?: 0.0) }
        return dot / (norm * other.norm)
    }

    operator fun plus(other: SparseVector): SparseVector {
        val sum = weights.toMutableMap()
        other.weights.forEach { (key, value) -> sum.merge(key, value, Double::plus) }
        return SparseVector(sum)
    }

    fun times(factor: Double): SparseVector = SparseVector(weights.mapValues { it.value * factor })

    override fun equals(other: Any?): Boolean = other is SparseVector && weights == other.weights

    override fun hashCode(): Int = weights.hashCode()

    override fun toString(): String = "SparseVector($weights)"

    companion object {
        val EMPTY = SparseVector(emptyMap())
    }
}
