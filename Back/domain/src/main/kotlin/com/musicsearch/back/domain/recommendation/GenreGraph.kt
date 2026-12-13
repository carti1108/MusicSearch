package com.musicsearch.back.domain.recommendation

import java.util.Locale
import kotlin.math.ln

/** 세부장르 id 규칙 (REC-001-A, MAP-001). 소문자, 앞뒤 공백 제거, 안쪽 공백은 하이픈. 크레이트 URL 경로에 그대로 쓴다 */
object GenreId {
    private val whitespace = Regex("\\s+")

    fun of(name: String): String = name.trim().lowercase(Locale.ROOT).replace(whitespace, "-")
}

/**
 * 장르 그래프의 세부장르 하나 (REC-001-A).
 *
 * @property parentIds 계보·뿌리 (유향)
 * @property relatedIds 명시적 인접·융합 (무향으로 본다)
 */
data class GenreNode(
    val id: String,
    val displayName: String,
    val categoryId: String,
    val parentIds: Set<String> = emptySet(),
    val relatedIds: Set<String> = emptySet(),
)

/**
 * 순수 다계층 장르 그래프 (REC-001-A, ADR-0014). 무드는 쓰지 않는다.
 *
 * 만들 때 검증하고 어기면 [IllegalStateException]이라 서버 기동이 실패한다:
 * id 중복 없음, `parentIds`·`relatedIds`는 사전에 있는 id, 자기 자신을 가리키지 않음, 상위 장르(`parentIds`) 순환 없음.
 */
class GenreGraph(nodes: List<GenreNode>) {
    /** id 순. 좌표 계산의 결정성이 이 순서에 기댄다 */
    val nodes: List<GenreNode> = nodes.sortedBy { it.id }

    private val byId: Map<String, GenreNode>
    private val direct: Map<String, Set<String>>
    private val parentWeight: Map<String, Double>

    init {
        val duplicated = nodes.groupBy { it.id }.filterValues { it.size > 1 }.keys
        check(duplicated.isEmpty()) { "장르 그래프: id 중복 $duplicated" }
        byId = this.nodes.associateBy { it.id }

        val unknown = this.nodes.flatMap { n -> (n.parentIds + n.relatedIds).filter { it !in byId }.map { "${n.id} → $it" } }
        check(unknown.isEmpty()) { "장르 그래프: 사전에 없는 장르 $unknown" }
        val selfLinked = this.nodes.filter { it.id in it.parentIds || it.id in it.relatedIds }.map { it.id }
        check(selfLinked.isEmpty()) { "장르 그래프: 자기 자신을 가리킴 $selfLinked" }
        val cyclic = parentCycleMembers()
        check(cyclic.isEmpty()) { "장르 그래프: 상위 장르 순환 $cyclic" }

        // 계보와 인접 모두 한쪽만 적어도 양쪽으로 본다
        val both = this.nodes.associate { it.id to mutableSetOf<String>() }
        this.nodes.forEach { n ->
            (n.parentIds + n.relatedIds).forEach { other -> both.getValue(n.id) += other; both.getValue(other) += n.id }
        }
        direct = both

        val childCount = this.nodes.flatMap { it.parentIds }.groupingBy { it }.eachCount()
        parentWeight = childCount.mapValues { (_, count) -> 1 - ln(count.toDouble()) / ln(this.nodes.size.toDouble()) }
    }

    fun find(id: String): GenreNode? = byId[id]

    /** 상위 장르를 따라가다 자기에게 돌아오는 노드 id (색칠 DFS) */
    private fun parentCycleMembers(): List<String> {
        val done = mutableSetOf<String>()
        val onPath = mutableSetOf<String>()
        val cyclic = mutableSetOf<String>()
        fun visit(id: String) {
            if (id in done) return
            onPath += id
            byId.getValue(id).parentIds.forEach { parent ->
                if (parent in onPath) cyclic += parent else visit(parent)
            }
            onPath -= id
            done += id
        }
        nodes.forEach { visit(it.id) }
        return cyclic.sorted()
    }

    /**
     * 두 세부장르의 그래프 점수 (REC-001-B): 직접 연결 [DIRECT], 그 밖에는 부모 공유 점수와
     * (대분류가 같으면) [SAME_CATEGORY] 중 큰 값, 둘 다 없으면 0.
     *
     * 부모 공유 = [SIBLING] × min(1, 공유한 부모 가중치 합 ÷ 둘 중 적은 부모 수).
     * 부모 가중치 = 1 − ln(하위 장르 수) ÷ ln(사전 장르 수)라 하위 장르가 많은 부모일수록 작다.
     */
    fun graphScore(a: String, b: String): Double {
        if (b in direct.getValue(a)) return DIRECT
        val left = byId.getValue(a)
        val right = byId.getValue(b)
        val sameCategory = if (left.categoryId == right.categoryId) SAME_CATEGORY else 0.0
        return maxOf(siblingScore(left, right), sameCategory)
    }

    private fun siblingScore(left: GenreNode, right: GenreNode): Double {
        val shared = left.parentIds.intersect(right.parentIds)
        if (shared.isEmpty()) return 0.0
        val weight = shared.sumOf(parentWeight::getValue)
        return SIBLING * minOf(1.0, weight / minOf(left.parentIds.size, right.parentIds.size))
    }

    companion object {
        const val DIRECT = 1.0
        const val SIBLING = 0.6
        const val SAME_CATEGORY = 0.3
    }
}
