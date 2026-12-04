package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.domain.track.MusicApp
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import java.time.Duration

/** 도메인 포트 [SimilarTracksCache]의 인메모리 구현 (ADR-0017). 키는 고른 앱과 시드의 정규화 키 */
@Component
class InMemorySimilarTracksCache internal constructor(
    private val cache: TtlCache<Pair<MusicApp, String>, SimilarTracks>,
) : SimilarTracksCache {

    @Autowired
    constructor() : this(TtlCache(MAX_ENTRIES))

    override fun get(seedKey: String, app: MusicApp): SimilarTracks? = cache.get(app to seedKey)

    override fun put(seedKey: String, app: MusicApp, result: SimilarTracks, ttl: Duration) =
        cache.put(app to seedKey, result, ttl)

    private companion object {
        const val MAX_ENTRIES = 1_000L
    }
}
