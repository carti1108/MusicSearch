package com.musicsearch.back.domain.recommendation

import java.util.Random
import kotlin.math.abs
import kotlin.math.exp
import kotlin.math.ln
import kotlin.math.max
import kotlin.math.min

/**
 * t-SNE 2D 투영 (REC-001-B, ADR-0023). 외부 수치 라이브러리 없이 구현하고, 기울기는 모든 쌍으로 정확히 계산한다.
 *
 * - 이웃 확률: 행마다 가까운 이웃 ⌊3·perplexity⌋ + 1개(거리, 같으면 번호 순)에만 확률을 준다.
 *   엔트로피가 ln(perplexity)가 되도록 이분 탐색한 exp(−β·거리)를 대칭화한다.
 *   perplexity는 [PERPLEXITY]이고 점이 적으면 (점 수 − 1) ÷ 3이다.
 * - 2D 쪽은 자유도 1 Student-t. 처음 [EXAGGERATION_ITERATIONS]회는 이웃 확률을 [EXAGGERATION]배로 키운다.
 * - 이동: 모멘텀(앞 구간 0.5, 뒤 구간 0.8)과 축별 이득 조정, 학습률 max(점 수 ÷ 48, 50). 뒤 구간을 시작할 때 이동량과 이득을 초기화한다.
 * - 시작 좌표는 고정 시작값의 표준편차 1e-4 정규 난수라 같은 거리 행렬이면 좌표가 비트 단위로 같다.
 */
object Tsne {
    const val PERPLEXITY = 30.0
    const val ITERATIONS = 1_000
    private const val EXAGGERATION = 12.0
    private const val EXAGGERATION_ITERATIONS = 250
    private const val EARLY_MOMENTUM = 0.5
    private const val LATE_MOMENTUM = 0.8
    private const val MIN_LEARNING_RATE = 50.0
    private const val MIN_GAIN = 0.01
    private const val INITIAL_SCALE = 1e-4
    private const val SEED = 0L
    private const val EPSILON = 1e-12
    private const val SEARCH_STEPS = 100
    private const val ENTROPY_TOLERANCE = 1e-5
    private const val NEIGHBORS_PER_PERPLEXITY = 3

    /** @param distances 대칭 거리 행렬 (대각 0) @return 행마다 (x, y). 정규화하지 않은 값 */
    fun project(distances: Array<DoubleArray>): List<Pair<Double, Double>> {
        val n = distances.size
        if (n == 0) return emptyList()
        if (n == 1) return listOf(0.0 to 0.0)
        val p = jointProbabilities(distances, min(PERPLEXITY, (n - 1) / 3.0))
        val y = optimize(p, n)
        return List(n) { y[2 * it] to y[2 * it + 1] }
    }

    /** 대칭 결합 확률 (행 우선 n×n). 합이 1 */
    private fun jointProbabilities(distances: Array<DoubleArray>, perplexity: Double): DoubleArray {
        val n = distances.size
        val p = DoubleArray(n * n)
        val target = ln(perplexity)
        val neighborCount = min(n - 1, (NEIGHBORS_PER_PERPLEXITY * perplexity).toInt() + 1)
        for (i in 0 until n) conditionalRow(distances[i], nearest(distances[i], i, neighborCount), target, p, i * n)
        val joint = DoubleArray(n * n)
        var sum = 0.0
        for (i in 0 until n) for (j in 0 until n) {
            val v = p[i * n + j] + p[j * n + i]
            joint[i * n + j] = v
            sum += v
        }
        for (k in joint.indices) joint[k] = max(joint[k] / sum, EPSILON)
        return joint
    }

    /** 자기 자신을 뺀 가장 가까운 [count]개. 거리가 같으면 번호 순 */
    private fun nearest(row: DoubleArray, i: Int, count: Int): IntArray =
        row.indices.filter { it != i }.sortedWith(compareBy({ row[it] }, { it })).take(count).toIntArray()

    /** [neighbors]의 조건부 확률을 엔트로피가 [target]이 되는 β로 채운다. 나머지는 0 */
    private fun conditionalRow(row: DoubleArray, neighbors: IntArray, target: Double, out: DoubleArray, offset: Int) {
        var beta = 1.0
        var low = Double.NEGATIVE_INFINITY
        var high = Double.POSITIVE_INFINITY
        repeat(SEARCH_STEPS) {
            var sum = 0.0
            var weighted = 0.0
            for (j in neighbors) {
                val v = exp(-row[j] * beta)
                out[offset + j] = v
                sum += v
                weighted += row[j] * v
            }
            if (sum == 0.0) sum = EPSILON
            val entropy = ln(sum) + beta * weighted / sum
            for (j in neighbors) out[offset + j] /= sum
            val diff = entropy - target
            if (abs(diff) <= ENTROPY_TOLERANCE) return
            if (diff > 0) {
                low = beta
                beta = if (high == Double.POSITIVE_INFINITY) beta * 2 else (beta + high) / 2
            } else {
                high = beta
                beta = if (low == Double.NEGATIVE_INFINITY) beta / 2 else (beta + low) / 2
            }
        }
    }

    private fun optimize(p: DoubleArray, n: Int): DoubleArray {
        val random = Random(SEED)
        val y = DoubleArray(2 * n) { random.nextGaussian() * INITIAL_SCALE }
        val update = DoubleArray(2 * n)
        val gains = DoubleArray(2 * n) { 1.0 }
        val gradient = DoubleArray(2 * n)
        val kernel = DoubleArray(n * n)
        val learningRate = max(n / EXAGGERATION / 4, MIN_LEARNING_RATE)
        for (iteration in 0 until ITERATIONS) {
            val early = iteration < EXAGGERATION_ITERATIONS
            if (iteration == EXAGGERATION_ITERATIONS) {
                update.fill(0.0)
                gains.fill(1.0)
            }
            computeGradient(p, if (early) EXAGGERATION else 1.0, y, n, kernel, gradient)
            val momentum = if (early) EARLY_MOMENTUM else LATE_MOMENTUM
            for (k in y.indices) {
                gains[k] = if (update[k] * gradient[k] < 0) gains[k] + 0.2 else max(gains[k] * 0.8, MIN_GAIN)
                update[k] = momentum * update[k] - learningRate * gains[k] * gradient[k]
                y[k] += update[k]
            }
        }
        return y
    }

    /** KL 발산의 기울기: 4 Σ_j (exaggeration·p_ij − q_ij) · (1 + |y_i − y_j|²)⁻¹ · (y_i − y_j) */
    private fun computeGradient(p: DoubleArray, exaggeration: Double, y: DoubleArray, n: Int, kernel: DoubleArray, out: DoubleArray) {
        var sum = 0.0
        for (i in 0 until n) for (j in i + 1 until n) {
            val dx = y[2 * i] - y[2 * j]
            val dy = y[2 * i + 1] - y[2 * j + 1]
            val v = 1.0 / (1.0 + dx * dx + dy * dy)
            kernel[i * n + j] = v
            kernel[j * n + i] = v
            sum += 2 * v
        }
        out.fill(0.0)
        for (i in 0 until n) {
            var gx = 0.0
            var gy = 0.0
            for (j in 0 until n) {
                if (i == j) continue
                val v = kernel[i * n + j]
                val q = max(v / sum, EPSILON)
                val m = (exaggeration * p[i * n + j] - q) * v
                gx += m * (y[2 * i] - y[2 * j])
                gy += m * (y[2 * i + 1] - y[2 * j + 1])
            }
            out[2 * i] = 4 * gx
            out[2 * i + 1] = 4 * gy
        }
    }
}
