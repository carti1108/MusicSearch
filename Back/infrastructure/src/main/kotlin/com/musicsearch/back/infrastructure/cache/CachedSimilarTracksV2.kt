package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.SimilarTracks

/**
 * 디깅 캐시에 저장하는 JSON의 v2 모양 (v1에서 곡의 spotifyUrl을 앱별 link로) (WTR-006). 곡 모양은 날씨 캐시와 같은 [CachedCurationV3.CachedTrack]을 쓴다.
 * 이 클래스나 CachedTrack의 모양을 바꿀 때는 키 버전(v2)도 함께 올린다.
 */
internal data class CachedSimilarTracksV2(
    val seedTitle: String,
    val seedArtist: String,
    val tracks: List<CachedCurationV3.CachedTrack>,
) {
    /** @throws IllegalArgumentException 알 수 없는 앱·링크 종류 값 (캐시 Miss로 처리된다) */
    fun toDomain(): SimilarTracks = SimilarTracks(seedTitle, seedArtist, tracks.map { it.toDomain() })

    companion object {
        fun from(result: SimilarTracks) = CachedSimilarTracksV2(
            seedTitle = result.seedTitle,
            seedArtist = result.seedArtist,
            tracks = result.tracks.map(CachedCurationV3.CachedTrack::from),
        )
    }
}
