package com.musicsearch.back.domain.recommendation

import java.util.Locale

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

    /** 두 세부장르의 그래프 점수: 직접 연결 [DIRECT], 부모 공유 [SIBLING], 대분류만 같음 [SAME_CATEGORY], 그 밖 0 */
    fun graphScore(a: String, b: String): Double {
        val left = byId.getValue(a)
        val right = byId.getValue(b)
        return when {
            b in direct.getValue(a) -> DIRECT
            left.parentIds.any(right.parentIds::contains) -> SIBLING
            left.categoryId == right.categoryId -> SAME_CATEGORY
            else -> 0.0
        }
    }

    companion object {
        const val DIRECT = 1.0
        const val SIBLING = 0.6
        const val SAME_CATEGORY = 0.3
    }
}
