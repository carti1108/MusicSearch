package com.musicsearch.back.domain.track

/**
 * 추천 곡 (WTR-005, WTR-010).
 *
 * @property id 같은 곡은 요청마다 항상 같은 값 (WTR-010 결정적 식별자)
 * @property mbid MusicBrainz 곡 ID. 소스에 없으면 null
 * @property imageUrl 앨범 아트. 없거나 더미 이미지면 null
 */
data class Track(
    val id: String,
    val title: String,
    val artist: String,
    val mbid: String?,
    val imageUrl: String?,
)
