package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * 카탈로그 밖 디깅 시드의 곡 장르를 실시간으로 주는 외부 소스 (REC-001-F ④). 1차 구현은 iTunes Search.
 *
 * 빈 집합은 "정보 없음"이고, 호출 자체가 실패하면 [SourceUnavailableException]을 던진다.
 */
fun interface GenreSource {
    fun recordingGenres(isrc: String?, title: String, artist: String): Set<String>
}
