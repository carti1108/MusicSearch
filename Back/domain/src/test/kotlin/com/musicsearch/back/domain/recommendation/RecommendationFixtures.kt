package com.musicsearch.back.domain.recommendation

/** 추천 테스트 공용 가짜 표와 곡 생성기 */
internal class FakeGenreTaxonomy(private val table: Map<String, String> = emptyMap()) : GenreTaxonomy {
    override fun categoryOf(genre: String): String? = table[genre]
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
