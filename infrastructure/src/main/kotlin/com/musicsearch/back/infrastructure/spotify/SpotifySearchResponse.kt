package com.musicsearch.back.infrastructure.spotify

import com.fasterxml.jackson.annotation.JsonProperty

/** Spotify `/v1/search?type=track` 응답 중 사용하는 필드만 선언한 외부 DTO */
internal data class SpotifySearchResponse(
    val tracks: Tracks? = null,
) {
    data class Tracks(val items: List<TrackItem> = emptyList())

    data class TrackItem(
        val name: String? = null,
        val artists: List<Artist> = emptyList(),
        val album: Album? = null,
        @JsonProperty("external_urls") val externalUrls: ExternalUrls? = null,
    )

    data class ExternalUrls(val spotify: String? = null)

    data class Artist(val name: String? = null)

    data class Album(
        val name: String? = null,
        @JsonProperty("album_type") val albumType: String? = null,
        @JsonProperty("release_date") val releaseDate: String? = null,
        // Spotify는 이미지를 큰 것부터 작은 순서로 준다
        val images: List<Image> = emptyList(),
    )

    data class Image(val url: String? = null)
}
