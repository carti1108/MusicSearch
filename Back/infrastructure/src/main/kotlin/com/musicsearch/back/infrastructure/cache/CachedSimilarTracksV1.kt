package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.SimilarTracks

/**
 * 디깅 캐시에 저장하는 JSON의 v1 모양 (WTR-006). 곡 모양은 날씨 캐시와 같은 [CachedCurationV2.CachedTrack]을 쓴다.
 * 이 클래스나 CachedTrack의 모양을 바꿀 때는 키 버전(v1)도 함께 올린다.
 */
internal data class CachedSimilarTracksV1(
    val seedTitle: String,
    val seedArtist: String,
    val tracks: List<CachedCurationV2.CachedTrack>,
) {
    fun toDomain(): SimilarTracks = SimilarTracks(seedTitle, seedArtist, tracks.map { it.toDomain() })

    companion object {
        fun from(result: SimilarTracks) = CachedSimilarTracksV1(
            seedTitle = result.seedTitle,
            seedArtist = result.seedArtist,
            tracks = result.tracks.map(CachedCurationV2.CachedTrack::from),
        )
    }
}
