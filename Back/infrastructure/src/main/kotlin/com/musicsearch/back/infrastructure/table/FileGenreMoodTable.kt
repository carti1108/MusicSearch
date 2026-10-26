package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreMoodTable
import com.musicsearch.back.domain.recommendation.SparseVector
import java.util.Locale

/** `genre-mood.json`: 무드 차원 목록, 대분류 × 무드 표, 세부장르 예외 표 */
data class GenreMoodTableFile(
    val moods: List<String>,
    val categories: Map<String, Map<String, Double>> = emptyMap(),
    val overrides: Map<String, Map<String, Double>> = emptyMap(),
)

/**
 * 대분류 무드와 세부장르 예외 (REC-001-A). 로드 시 `moods` 밖의 무드 키나 대분류 목록 밖의 대분류가 있으면 기동 실패.
 */
class FileGenreMoodTable(table: GenreMoodTableFile, knownCategories: Set<String>) : GenreMoodTable {
    private val byCategory: Map<String, SparseVector>
    private val byGenre: Map<String, SparseVector>

    init {
        val moods = table.moods.toSet()
        val unknownCategories = table.categories.keys - knownCategories
        check(unknownCategories.isEmpty()) { "genre-mood: 대분류 목록에 없는 대분류 $unknownCategories" }
        val unknownMoods = (table.categories.values + table.overrides.values).flatMap { it.keys }.toSet() - moods
        check(unknownMoods.isEmpty()) { "genre-mood: moods에 없는 무드 $unknownMoods" }

        byCategory = table.categories.mapValues { SparseVector(it.value) }
        byGenre = table.overrides.entries.associate { it.key.trim().lowercase(Locale.ROOT) to SparseVector(it.value) }
    }

    override fun moodOfCategory(category: String): SparseVector = byCategory[category] ?: SparseVector.EMPTY

    override fun moodOverride(genre: String): SparseVector? = byGenre[genre]
}
