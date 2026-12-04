package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreId
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import java.util.Locale

/**
 * `genre-taxonomy.json`: 대분류 목록, 장르 → 대분류 직접 매핑(Apple 장르, 수동 매핑 포함), 선택적 계보·인접 (REC-001-A).
 *
 * `relations`의 키와 값은 장르 이름이고 [GenreId] 규칙으로 id가 된다. 없으면 계보 없는 그래프다.
 */
data class GenreTaxonomyTable(
    val categories: List<String>,
    val genreToCategory: Map<String, String> = emptyMap(),
    val relations: Map<String, Relation> = emptyMap(),
) {
    data class Relation(
        val parentIds: List<String> = emptyList(),
        val relatedIds: List<String> = emptyList(),
    )

    /**
     * 같은 id가 되는 장르(`Post Rock`, `post-rock`)는 한 노드로 합치고, 표시 이름은 파일에서 먼저 나온 이름의 소문자다.
     * 같은 id가 서로 다른 대분류거나 `relations` 키가 사전에 없으면 [IllegalStateException]. 나머지 검증은 [GenreGraph]가 한다.
     */
    fun toGenreGraph(): GenreGraph {
        val byId = genreToCategory.entries.groupBy { GenreId.of(it.key) }
        val conflicts = byId.filterValues { entries -> entries.map { it.value }.toSet().size > 1 }.keys
        check(conflicts.isEmpty()) { "genre-taxonomy: 같은 장르가 서로 다른 대분류 $conflicts" }

        val links = relations.entries.groupBy({ GenreId.of(it.key) }, { it.value })
        val unknownKeys = links.keys.filter { it !in byId }
        check(unknownKeys.isEmpty()) { "genre-taxonomy: relations에 사전에 없는 장르 $unknownKeys" }

        return GenreGraph(
            byId.map { (id, entries) ->
                val relation = links[id].orEmpty()
                GenreNode(
                    id = id,
                    displayName = entries.first().key.trim().lowercase(Locale.ROOT),
                    categoryId = entries.first().value,
                    parentIds = relation.flatMap { it.parentIds }.map(GenreId::of).toSet(),
                    relatedIds = relation.flatMap { it.relatedIds }.map(GenreId::of).toSet(),
                )
            },
        )
    }
}

/** 표의 수동 매핑으로 대분류를 찾는다. 표에 없는 장르는 미분류다 (REC-001-A, REC-001 3절) */
class FileGenreTaxonomy(table: GenreTaxonomyTable) : GenreTaxonomy {
    private val direct: Map<String, String> = table.genreToCategory.mapKeys { normalize(it.key) }

    init {
        val categories = table.categories.toSet()
        val unknown = direct.values.filter { it !in categories }.toSet()
        check(unknown.isEmpty()) { "genre-taxonomy: categories에 없는 대분류 $unknown" }
    }

    override fun categoryOf(genre: String): String? = direct[normalize(genre)]

    private fun normalize(genre: String) = genre.trim().lowercase(Locale.ROOT)
}
