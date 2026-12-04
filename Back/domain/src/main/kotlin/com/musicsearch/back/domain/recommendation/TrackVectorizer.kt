package com.musicsearch.back.domain.recommendation

import java.util.Locale

/**
 * 곡 장르 → 장르 벡터 (REC-001-A). 무드는 쓰지 않는다 (ADR-0014).
 *
 * 대분류 칸은 `cat:` 접두어로 세부장르 칸과 섞이지 않게 한다.
 */
class TrackVectorizer(
    private val taxonomy: GenreTaxonomy,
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

    private fun normalize(genres: Set<String>): Set<String> =
        genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()

    companion object {
        const val CATEGORY_PREFIX = "cat:"
    }
}
