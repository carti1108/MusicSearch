package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.Track

/** 디깅 결과. 시드는 요청에 온 표기 그대로 돌려준다 (DIG-001) */
data class SimilarTracks(
    val seedTitle: String,
    val seedArtist: String,
    val tracks: List<Track>,
)
