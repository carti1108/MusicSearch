package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.track.Track

/**
 * 카탈로그 곡 (REC-001 3절).
 *
 * @property id `isrc:{ISRC}`, 없으면 `key:{정규화 키}` (WTR-010)
 * @property genres 세부장르 이름 (가수 사전, Apple 장르). 비어 있으면 장르 없음
 * @property popularity 차트 순위 기록에서 계산한 0~1 값. 차트에 없던 곡은 0
 * @property albumId 수집원의 앨범 id (iTunes `collectionId`). 모르면 null
 * @property albumTitle 수집원의 앨범 제목 (iTunes `collectionName`). 모르면 null
 */
data class CatalogTrack(
    val id: String,
    val title: String,
    val artist: String,
    val isrc: String?,
    val mbid: String?,
    val releaseDate: String?,
    val genres: Set<String>,
    val popularity: Double,
    val albumId: String? = null,
    val albumTitle: String? = null,
) {
    val key: String get() = TrackKey.of(title, artist)

    val artistKey: String get() = TrackKey.ofArtist(artist)

    /** 앨범 아트는 응답 시점의 Spotify 보강에서만 채운다 (WTR-011) */
    fun toTrack(): Track = Track(
        id = id,
        title = title,
        artist = artist,
        mbid = mbid,
        imageUrl = null,
        releaseDate = releaseDate,
    )
}
