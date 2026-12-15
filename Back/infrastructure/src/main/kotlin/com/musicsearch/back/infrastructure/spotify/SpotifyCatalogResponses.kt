package com.musicsearch.back.infrastructure.spotify

import com.fasterxml.jackson.annotation.JsonProperty

/** Spotify `/v1/search`(곡·앨범)와 `/v1/albums/{id}/tracks` 응답 중 검색에 쓰는 필드 */
internal data class SpotifyCatalogSearchResponse(
    val tracks: Page<Track>? = null,
    val albums: Page<Album>? = null,
) {
    data class Page<T>(val items: List<T> = emptyList())

    data class Track(
        val id: String? = null,
        val name: String? = null,
        val artists: List<Artist> = emptyList(),
        val album: Album? = null,
    )

    data class Album(
        val id: String? = null,
        val name: String? = null,
        val artists: List<Artist> = emptyList(),
        @JsonProperty("release_date") val releaseDate: String? = null,
        @JsonProperty("total_tracks") val totalTracks: Int? = null,
        @JsonProperty("album_type") val albumType: String? = null,
        // 큰 것부터 작은 순서
        val images: List<Image> = emptyList(),
    )

    data class Artist(val name: String? = null)

    data class Image(val url: String? = null)
}

internal data class SpotifyAlbumTracksResponse(val items: List<SpotifyCatalogSearchResponse.Track> = emptyList())
