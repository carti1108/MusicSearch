package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import java.util.Locale

/** `genre-taxonomy.json`: 대분류 목록과 장르 → 대분류 직접 매핑 (Apple 장르, 수동 매핑 포함) */
data class GenreTaxonomyTable(
    val categories: List<String>,
    val genreToCategory: Map<String, String> = emptyMap(),
)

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
