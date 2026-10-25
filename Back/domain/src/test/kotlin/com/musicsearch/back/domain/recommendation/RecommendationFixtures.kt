package com.musicsearch.back.domain.recommendation

/** 추천 테스트 공용 가짜 표와 곡 생성기 */
internal class FakeGenreTaxonomy(private val table: Map<String, String> = emptyMap()) : GenreTaxonomy {
    override fun categoryOf(genre: String): String? = table[genre]
}

internal class FakeGenreMoodTable(
    private val categories: Map<String, Map<String, Double>> = emptyMap(),
    private val overrides: Map<String, Map<String, Double>> = emptyMap(),
) : GenreMoodTable {
    override fun moodOfCategory(category: String): SparseVector =
        categories[category]?.let(::SparseVector) ?: SparseVector.EMPTY

    override fun moodOverride(genre: String): SparseVector? = overrides[genre]?.let(::SparseVector)
}

internal fun track(
    title: String,
    artist: String = "Artist $title",
    genres: Set<String> = emptySet(),
    popularity: Double = 0.0,
    id: String = "key:" + TrackKey.of(title, artist),
) = CatalogTrack(
    id = id, title = title, artist = artist, isrc = null, mbid = null,
    releaseDate = null, genres = genres, popularity = popularity,
)
