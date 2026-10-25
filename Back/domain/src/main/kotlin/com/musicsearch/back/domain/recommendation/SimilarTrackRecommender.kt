package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.Track

/**
 * 시드 곡과 비슷한 곡을 추천하는 포트 (DIG-001, REC-001). 시드는 앱 검색에서 오므로 곡명과 아티스트로만 받는다.
 *
 * @throws InvalidSeedException 곡명이나 아티스트가 공백일 때
 * @throws SourceUnavailableException 시드 장르를 못 찾았거나 0곡일 때 (WTR-007)
 */
interface SimilarTrackRecommender {
    fun recommend(title: String, artist: String, limit: Int): List<Track>
}
