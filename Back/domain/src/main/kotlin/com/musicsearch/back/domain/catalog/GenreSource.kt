package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * 곡·아티스트 장르와 장르 상하위 관계를 주는 외부 소스 (REC-001 3절). 1차 구현은 MusicBrainz.
 *
 * 빈 집합은 "정보 없음"이고, 호출 자체가 실패하면 [SourceUnavailableException]을 던진다.
 */
interface GenreSource {
    fun recordingGenres(isrc: String?, title: String, artist: String): Set<String>

    fun artistGenres(artist: String): Set<String>

    /** 이 장르가 하위장르로 속한 상위 장르들. 수집 시에만 부르고 추천 중에는 부르지 않는다 */
    fun parentGenres(genre: String): Set<String>
}
