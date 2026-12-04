package com.musicsearch.back.domain.track

/**
 * 고른 앱([app]) 기준으로 곡에 이미지, 앨범 정보, 발매일, 곡 링크를 채우는 포트 (ADR-0002, ADR-0013, WTR-011).
 * 앱마다 어댑터가 하나이고, 어댑터가 없는 앱은 보강 없이 응답한다.
 *
 * 약속: 예외를 던지지 않는다. 보강에 실패한 곡은 원본 그대로 두며, 입력과 같은 순서·같은 개수로 돌려준다.
 * 보강 실패로 추천 곡이 바뀌거나 전체 추천이 실패하지 않게 하기 위해서다 (WTR-011).
 */
interface TrackMetadataEnricher {
    val app: MusicApp

    fun enrich(tracks: List<Track>): List<Track>
}
