package com.musicsearch.back.domain.track

/**
 * 추천 곡 (WTR-005, WTR-010, WTR-011).
 *
 * @property id 같은 곡은 요청마다 항상 같은 값 (WTR-010 결정적 식별자)
 * @property mbid MusicBrainz 곡 ID. 소스에 없으면 null
 * @property imageUrl 앨범 아트 (가장 큰 이미지). 없거나 더미 이미지면 null
 * @property thumbnailUrl 앨범 아트 (가장 작은 이미지). 메타데이터 보강 전에는 null
 * @property releaseDate 소스가 준 문자열 그대로 (`yyyy`, `yyyy-MM`, `yyyy-MM-dd`, ISO 8601 축약 날짜)
 * @property spotifyUrl Spotify 곡 페이지 URL. 보강 전이거나 실패하면 null (WTR-011)
 */
data class Track(
    val id: String,
    val title: String,
    val artist: String,
    val mbid: String?,
    val imageUrl: String?,
    val thumbnailUrl: String? = null,
    val albumTitle: String? = null,
    val albumType: String? = null,
    val releaseDate: String? = null,
    val spotifyUrl: String? = null,
)
