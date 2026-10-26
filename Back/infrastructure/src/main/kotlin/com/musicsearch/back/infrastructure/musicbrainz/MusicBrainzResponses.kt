package com.musicsearch.back.infrastructure.musicbrainz

import com.fasterxml.jackson.annotation.JsonIgnoreProperties

/** MusicBrainz WS/2 응답에서 쓰는 필드만 */
@JsonIgnoreProperties(ignoreUnknown = true)
data class MusicBrainzGenres(val genres: List<Genre> = emptyList()) {
    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Genre(val name: String = "", val count: Int = 0)
}

/** `/isrc/{isrc}`, `/recording?query=`, `/artist?query=` 응답 */
@JsonIgnoreProperties(ignoreUnknown = true)
data class MusicBrainzSearch(
    val recordings: List<Hit> = emptyList(),
    val artists: List<Hit> = emptyList(),
) {
    /** ISRC 조회 결과에는 score가 없어 100으로 본다 */
    @JsonIgnoreProperties(ignoreUnknown = true)
    data class Hit(val id: String = "", val score: Int = 100)
}
