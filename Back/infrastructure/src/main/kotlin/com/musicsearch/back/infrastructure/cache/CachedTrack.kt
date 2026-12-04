package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink

/** 캐시 JSON의 곡 모양 (WTR-006 규칙 계승). 모양을 바꾸면 이 곡을 담는 캐시의 키 버전도 함께 올린다 */
internal data class CachedTrack(
    val id: String,
    val title: String,
    val artist: String,
    val mbid: String? = null,
    val imageUrl: String? = null,
    val thumbnailUrl: String? = null,
    val albumTitle: String? = null,
    val albumType: String? = null,
    val releaseDate: String? = null,
    val link: CachedLink? = null,
) {
    fun toDomain(): Track = Track(
        id = id,
        title = title,
        artist = artist,
        mbid = mbid,
        imageUrl = imageUrl,
        thumbnailUrl = thumbnailUrl,
        albumTitle = albumTitle,
        albumType = albumType,
        releaseDate = releaseDate,
        link = link?.toDomain(),
    )

    companion object {
        fun from(track: Track): CachedTrack = CachedTrack(
            id = track.id,
            title = track.title,
            artist = track.artist,
            mbid = track.mbid,
            imageUrl = track.imageUrl,
            thumbnailUrl = track.thumbnailUrl,
            albumTitle = track.albumTitle,
            albumType = track.albumType,
            releaseDate = track.releaseDate,
            link = track.link?.let(CachedLink::from),
        )
    }
}

/** 앱과 종류는 enum 이름으로 저장한다 */
internal data class CachedLink(val app: String, val url: String, val kind: String) {
    /** @throws IllegalArgumentException 알 수 없는 앱·종류 (캐시 Miss로 처리된다) */
    fun toDomain(): TrackLink = TrackLink(MusicApp.valueOf(app), url, TrackLink.Kind.valueOf(kind))

    companion object {
        fun from(link: TrackLink) = CachedLink(link.app.name, link.url, link.kind.name)
    }
}
