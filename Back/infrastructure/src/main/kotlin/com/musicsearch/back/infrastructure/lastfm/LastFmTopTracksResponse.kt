package com.musicsearch.back.infrastructure.lastfm

import com.fasterxml.jackson.annotation.JsonFormat
import com.fasterxml.jackson.annotation.JsonProperty

/**
 * Last.fm `tag.gettoptracks` 응답 중 사용하는 필드만 선언한 외부 DTO.
 *
 * Last.fm은 실패해도 HTTP 200으로 `{"error": 6, "message": "..."}`를 줄 수 있어서
 * 정상 응답(tracks)과 에러 응답(error) 필드를 모두 선택값으로 받는다 (COM-006).
 */
internal data class LastFmTopTracksResponse(
    val tracks: Tracks? = null,
    val error: Int? = null,
    val message: String? = null,
) {
    data class Tracks(
        // 결과가 1곡이면 배열 대신 객체 하나로 오는 경우에도 목록으로 받는다
        @JsonFormat(with = [JsonFormat.Feature.ACCEPT_SINGLE_VALUE_AS_ARRAY])
        val track: List<TrackItem> = emptyList(),
    )

    data class TrackItem(
        val name: String? = null,
        val artist: Artist? = null,
        val mbid: String? = null,
        val image: List<Image> = emptyList(),
    )

    data class Artist(val name: String? = null)

    data class Image(
        // JSON 키가 "#text"라서 Kotlin 이름과 연결한다 (iOS CodingKeys의 case text = "#text")
        @JsonProperty("#text") val text: String? = null,
        val size: String? = null,
    )
}
