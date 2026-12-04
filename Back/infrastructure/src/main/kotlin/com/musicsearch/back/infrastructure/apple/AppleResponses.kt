package com.musicsearch.back.infrastructure.apple

import com.fasterxml.jackson.annotation.JsonIgnoreProperties

/** Apple Music 차트 RSS 응답에서 쓰는 필드만 (`/api/v2/{country}/music/most-played/{n}/songs.json`) */
@JsonIgnoreProperties(ignoreUnknown = true)
data class AppleChartResponse(val feed: Feed = Feed()) {
    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Feed(val results: List<Song> = emptyList())

    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Song(
        val name: String = "",
        val artistName: String = "",
        val releaseDate: String? = null,
        val genres: List<Genre> = emptyList(),
    )

    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Genre(val name: String = "")
}

/** iTunes Search 응답에서 쓰는 필드만 (`/search?entity=song`) */
@JsonIgnoreProperties(ignoreUnknown = true)
data class ITunesSearchResponse(val results: List<Result> = emptyList()) {
    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Result(
        val kind: String? = null,
        val trackName: String? = null,
        val artistName: String? = null,
        val releaseDate: String? = null,
        val primaryGenreName: String? = null,
        val collectionId: Long? = null,
        val collectionName: String? = null,
    )
}
