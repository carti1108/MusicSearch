package com.musicsearch.back.domain.track

/**
 * 곡에 앨범 아트, 앨범 정보, 발매일 같은 메타데이터를 채우는 포트 (ADR-0002, WTR-011).
 *
 * 약속: 예외를 던지지 않는다. 보강에 실패한 곡은 원본 그대로 두며, 입력과 같은 순서·같은 개수로 돌려준다.
 * 보강 실패로 전체 추천을 실패시키지 않기 위해서다 (WTR-011).
 */
interface TrackMetadataEnricher {
    fun enrich(tracks: List<Track>): List<Track>
}
