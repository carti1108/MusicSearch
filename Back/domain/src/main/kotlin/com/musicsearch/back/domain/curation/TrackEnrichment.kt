package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLinks
import com.musicsearch.back.domain.track.TrackMetadataEnricher

/**
 * 추천 곡에 고른 앱 기준의 이미지·링크를 붙인다 (WTR-011, ADR-0013). 날씨·디깅 공용.
 *
 * 곡을 빼거나 순서를 바꾸지 않는다. 이미지 출처가 추천 결과를 좌우하지 않게 하기 위해서다.
 * 링크가 없는 곡에는 검색 링크를 붙인다. 이 결과는 응답과 응답 캐시에만 쓰고 카탈로그에 저장하지 않는다.
 */
class TrackEnrichment(enrichers: List<TrackMetadataEnricher>) {

    /** @property degraded 어댑터가 있는데 한 곡도 보강되지 않음(장애로 보고 짧게 캐시, WTR-006) */
    data class Result(val tracks: List<Track>, val degraded: Boolean)

    private val byApp: Map<MusicApp, TrackMetadataEnricher> = enrichers.associateBy { it.app }

    init {
        require(byApp.size == enrichers.size) { "앱마다 보강 어댑터는 하나: ${enrichers.map { it.app }}" }
    }

    fun enrich(tracks: List<Track>, app: MusicApp): Result {
        val enricher = byApp[app]
        val enriched = enricher?.enrich(tracks) ?: tracks
        // 포트 약속(같은 개수·순서)을 어긴 어댑터 결과는 쓰지 않는다
        val safe = if (enriched.size == tracks.size) enriched else tracks
        val degraded = enricher != null && tracks.isNotEmpty() && tracks.zip(safe).all { (original, result) -> original == result }
        // 다른 앱의 링크는 쓰지 않는다
        val linked = safe.map { if (it.link?.app == app) it else it.copy(link = TrackLinks.search(app, it.title, it.artist)) }
        return Result(linked, degraded)
    }
}
