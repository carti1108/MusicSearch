package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import java.util.Locale
import java.util.concurrent.ConcurrentHashMap

/** `genre-taxonomy.json`: 대분류 목록과 장르 → 대분류 직접 매핑 (Apple 장르, 수동 매핑 포함) */
data class GenreTaxonomyTable(
    val categories: List<String>,
    val genreToCategory: Map<String, String> = emptyMap(),
)

/**
 * 표 + 장르 상하위 관계로 대분류를 찾는다 (REC-001-A, REC-001 3절).
 *
 * 표에 있으면 바로, 없으면 부모를 너비 우선으로 [maxDepth]단계까지 올라가 표에 있는 첫 장르의 대분류.
 * [parentLookup]은 카탈로그에 저장된 상하위 관계를 읽는다(네트워크 없음). 조회 실패는 미분류로 본다.
 * 찾은 대분류만 캐시하고 미분류는 캐시하지 않는다(수집으로 관계가 늘면 다음 스냅샷에서 다시 풀리도록).
 */
class FileGenreTaxonomy(
    table: GenreTaxonomyTable,
    private val parentLookup: (String) -> Set<String>,
    private val maxDepth: Int = 5,
) : GenreTaxonomy {
    private val direct: Map<String, String> = table.genreToCategory.mapKeys { normalize(it.key) }
    private val resolved = ConcurrentHashMap<String, String>()

    init {
        val categories = table.categories.toSet()
        val unknown = direct.values.filter { it !in categories }.toSet()
        check(unknown.isEmpty()) { "genre-taxonomy: categories에 없는 대분류 $unknown" }
    }

    override fun categoryOf(genre: String): String? {
        val key = normalize(genre)
        direct[key]?.let { return it }
        resolved[key]?.let { return it }
        return climb(key)?.also { resolved[key] = it }
    }

    private fun climb(start: String): String? {
        val visited = mutableSetOf(start)
        var frontier = listOf(start)
        repeat(maxDepth) {
            frontier = frontier.flatMap(::parentsOf).filter(visited::add)
            frontier.firstNotNullOfOrNull(direct::get)?.let { return it }
            if (frontier.isEmpty()) return null
        }
        return null
    }

    private fun parentsOf(genre: String): List<String> =
        runCatching { parentLookup(genre) }.getOrDefault(emptySet()).map(::normalize)

    private fun normalize(genre: String) = genre.trim().lowercase(Locale.ROOT)
}
