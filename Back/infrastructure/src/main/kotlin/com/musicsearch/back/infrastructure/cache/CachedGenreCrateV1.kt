package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.CrateAlbum
import com.musicsearch.back.domain.curation.GenreCrate

/**
 * 크레이트 캐시에 저장하는 JSON의 v1 모양 (REC-001-D). 곡 모양은 [CachedTrack].
 * 이 클래스나 CachedTrack의 모양을 바꿀 때는 키 버전(v1)도 함께 올린다.
 */
internal data class CachedGenreCrateV1(
    val genreId: String,
    val genreName: String,
    val albums: List<CachedAlbum>,
    val tracks: List<CachedTrack>,
) {
    /** @throws IllegalArgumentException 알 수 없는 앱·링크 종류 값 (캐시 Miss로 처리된다) */
    fun toDomain(): GenreCrate = GenreCrate(genreId, genreName, albums.map { it.toDomain() }, tracks.map { it.toDomain() })

    companion object {
        fun from(crate: GenreCrate) = CachedGenreCrateV1(
            genreId = crate.genreId,
            genreName = crate.genreName,
            albums = crate.albums.map(CachedAlbum::from),
            tracks = crate.tracks.map(CachedTrack::from),
        )
    }
}

internal data class CachedAlbum(val id: String, val title: String, val artist: String, val imageUrl: String? = null) {
    fun toDomain(): CrateAlbum = CrateAlbum(id, title, artist, imageUrl)

    companion object {
        fun from(album: CrateAlbum) = CachedAlbum(album.id, album.title, album.artist, album.imageUrl)
    }
}
