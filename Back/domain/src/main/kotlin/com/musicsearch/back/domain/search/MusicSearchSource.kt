package com.musicsearch.back.domain.search

/** 검색 결과 곡 (ARC-010). `releaseDate`는 출처가 준 그대로(연·연월·연월일) */
data class SearchedTrack(
    val id: String,
    val title: String,
    val artist: String,
    val albumId: String?,
    val albumTitle: String?,
    val artworkUrl: String?,
    val releaseDate: String?,
)

/** 검색 결과 앨범. 앱이 수록곡 수로 싱글·EP·정규를 추정한다 (ARC-021) */
data class SearchedAlbum(
    val id: String,
    val title: String,
    val artist: String,
    val artworkUrl: String?,
    val releaseDate: String?,
    val trackCount: Int?,
    val albumType: String?,
)

/** 앨범 수록곡 */
data class AlbumTrack(val id: String, val title: String, val artist: String)

/**
 * 곡·앨범 검색 포트 (ADR-0025). 지금 구현은 Spotify, 공개 배포 때 바꾼다(#98).
 * 실패하면 `SourceUnavailableException(SourceKind.SEARCH)`를 던진다.
 */
interface MusicSearchSource {
    fun searchTracks(query: String, market: String?, limit: Int): List<SearchedTrack>
    fun searchAlbums(query: String, market: String?, limit: Int): List<SearchedAlbum>
    fun albumTracks(albumId: String, market: String?): List<AlbumTrack>
}
