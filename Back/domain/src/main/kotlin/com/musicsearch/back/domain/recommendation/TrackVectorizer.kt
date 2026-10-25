package com.musicsearch.back.domain.recommendation

import java.util.Locale

/**
 * 곡 장르 → 장르 벡터·무드 벡터 (REC-001-A).
 *
 * 대분류 칸은 `cat:` 접두어로 세부장르 칸과 섞이지 않게 한다.
 */
class TrackVectorizer(
    private val taxonomy: GenreTaxonomy,
    private val moodTable: GenreMoodTable,
    private val settings: RecommendationSettings,
) {
    /** 세부장르 칸 [RecommendationSettings.subgenreWeight], 그 대분류 칸 [RecommendationSettings.categoryWeight] */
    fun genreVector(genres: Set<String>): SparseVector {
        val weights = mutableMapOf<String, Double>()
        normalize(genres).forEach { genre ->
            weights[genre] = settings.subgenreWeight
            taxonomy.categoryOf(genre)?.let { weights[CATEGORY_PREFIX + it] = settings.categoryWeight }
        }
        return SparseVector(weights)
    }

    /** 장르마다 예외 무드, 없으면 대분류 무드를 고른 뒤 무드가 있는 장르 수로 나눈 평균 */
    fun moodVector(genres: Set<String>): SparseVector {
        val moods = normalize(genres).mapNotNull { genre ->
            moodTable.moodOverride(genre) ?: taxonomy.categoryOf(genre)?.let(moodTable::moodOfCategory)
        }.filterNot { it.isZero() }
        if (moods.isEmpty()) return SparseVector.EMPTY
        return moods.reduce(SparseVector::plus).times(1.0 / moods.size)
    }

    private fun normalize(genres: Set<String>): Set<String> =
        genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()

    companion object {
        const val CATEGORY_PREFIX = "cat:"
    }
}
