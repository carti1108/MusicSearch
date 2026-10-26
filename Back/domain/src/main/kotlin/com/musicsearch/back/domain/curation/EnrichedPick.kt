package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.Track

/**
 * 보강(앨범 아트 등)을 거친 후보에서 응답 곡을 고른다 (WTR-011). 날씨·디깅 공용.
 *
 * - 보강된 곡(원본과 달라진 곡)이 하나라도 있으면 보강된 곡만 순서대로 [limit]곡까지. 못 찾은 곡은 응답에서 빠진다.
 * - 한 곡도 보강되지 않으면(Spotify 장애) 원본 앞 [limit]곡을 그대로 고르고 [Picked.degraded]로 표시한다(짧게 캐시).
 * 이 판단은 응답할 때만 하며, 결과를 카탈로그에 저장하지 않는다.
 */
object EnrichedPick {

    data class Picked(val tracks: List<Track>, val degraded: Boolean)

    fun pick(candidates: List<Track>, enriched: List<Track>, limit: Int): Picked {
        val found = candidates.zip(enriched).filter { (original, result) -> original != result }.map { it.second }
        return if (found.isEmpty()) Picked(enriched.take(limit), degraded = true) else Picked(found.take(limit), degraded = false)
    }
}
