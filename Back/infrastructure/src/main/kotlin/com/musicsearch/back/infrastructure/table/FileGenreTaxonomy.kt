package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreId
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import java.util.Locale

/**
 * `genre-taxonomy.json`: 대분류 목록, 장르 → 대분류 직접 매핑, 선택적 계보·인접, 별칭, 출처 (REC-001-A, REC-001 3절 장르 사전).
 *
 * `relations`·`aliases`·`sources`의 키와 값은 장르 이름이고 [GenreId] 규칙으로 id가 된다. 없으면 계보 없는 그래프다.
 * 가져오기 도구(ADR-0021)가 만든다.
 */
data class GenreTaxonomyTable(
    val categories: List<String>,
    val genreToCategory: Map<String, String> = emptyMap(),
    val relations: Map<String, Relation> = emptyMap(),
    val aliases: Map<String, List<String>> = emptyMap(),
    val sources: Map<String, String> = emptyMap(),
) {
    data class Relation(
        val parentIds: List<String> = emptyList(),
        val relatedIds: List<String> = emptyList(),
    )

    /**
     * 같은 id가 되는 장르(`Post Rock`, `post-rock`)는 한 노드로 합치고, 표시 이름은 파일에서 먼저 나온 이름의 소문자다.
     * 같은 id가 서로 다른 대분류, `relations`·`aliases`·`sources` 키가 사전에 없음, 별칭이 다른 장르나 별칭과 겹침,
     * 허용되지 않은 출처면 [IllegalStateException]. 나머지 검증(참조·순환)은 [GenreGraph]가 한다.
     */
    fun toGenreGraph(): GenreGraph {
        val byId = genreToCategory.entries.groupBy { GenreId.of(it.key) }
        val conflicts = byId.filterValues { entries -> entries.map { it.value }.toSet().size > 1 }.keys
        check(conflicts.isEmpty()) { "genre-taxonomy: 같은 장르가 서로 다른 대분류 $conflicts" }

        val links = relations.entries.groupBy({ GenreId.of(it.key) }, { it.value })
        checkKnown("relations", links.keys, byId.keys)
        checkKnown("aliases", aliases.keys.map(GenreId::of), byId.keys)
        checkKnown("sources", sources.keys.map(GenreId::of), byId.keys)
        val badSources = sources.filterValues { it !in ALLOWED_SOURCES }
        check(badSources.isEmpty()) { "genre-taxonomy: 허용되지 않은 출처 $badSources (허용 $ALLOWED_SOURCES)" }
        val aliasIds = aliases.values.flatten().map(GenreId::of)
        val clashing = aliasIds.filter { it in byId } + aliasIds.groupBy { it }.filterValues { it.size > 1 }.keys
        check(clashing.isEmpty()) { "genre-taxonomy: 별칭이 장르나 다른 별칭과 겹침 ${clashing.toSet()}" }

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

    private fun checkKnown(field: String, keys: Collection<String>, known: Set<String>) {
        val unknown = keys.filter { it !in known }
        check(unknown.isEmpty()) { "genre-taxonomy: ${field}에 사전에 없는 장르 $unknown" }
    }

    companion object {
        /** 장르 사전 출처 (REC-001 3절 장르 사전, ADR-0021) */
        val ALLOWED_SOURCES = setOf("musicbrainz", "wikipedia", "wikidata", "ai", "legacy")
    }
}

/** 표의 매핑으로 대분류를 찾는다. 별칭은 본래 장르의 대분류를 준다. 표에 없는 장르는 미분류다 (REC-001-A, REC-001 3절) */
class FileGenreTaxonomy(table: GenreTaxonomyTable) : GenreTaxonomy {
    private val direct: Map<String, String> = run {
        val own = table.genreToCategory.mapKeys { normalize(it.key) }
        val byAlias = table.aliases.flatMap { (genre, names) ->
            val category = own[normalize(genre)] ?: return@flatMap emptyList()
            names.map { normalize(it) to category }
        }
        byAlias.toMap() + own
    }

    init {
        val categories = table.categories.toSet()
        val unknown = direct.values.filter { it !in categories }.toSet()
        check(unknown.isEmpty()) { "genre-taxonomy: categories에 없는 대분류 $unknown" }
    }

    override fun categoryOf(genre: String): String? = direct[normalize(genre)]

    private fun normalize(genre: String) = genre.trim().lowercase(Locale.ROOT)
}
