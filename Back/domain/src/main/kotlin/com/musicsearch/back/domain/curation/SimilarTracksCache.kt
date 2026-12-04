package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.MusicApp
import java.time.Duration

/**
 * 디깅 결과 캐시 포트 (WTR-006). 키는 고른 앱과 시드의 정규화 키다.
 *
 * 약속: 캐시는 성능용 장치이므로 예외를 던지지 않는다 (fail-open).
 * 캐시를 쓸 수 없으면 조회는 null(Miss)을 돌려주고, 저장은 조용히 무시한다.
 */
interface SimilarTracksCache {
    fun get(seedKey: String, app: MusicApp): SimilarTracks?

    fun put(seedKey: String, app: MusicApp, result: SimilarTracks, ttl: Duration)
}
