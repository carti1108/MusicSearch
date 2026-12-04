package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.GenreCrate
import com.musicsearch.back.domain.curation.GenreCrateCache
import com.musicsearch.back.domain.track.MusicApp
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import java.time.Duration

/** 도메인 포트 [GenreCrateCache]의 인메모리 구현 (ADR-0017). 키는 고른 앱과 장르 id */
@Component
class InMemoryGenreCrateCache internal constructor(
    private val cache: TtlCache<Pair<MusicApp, String>, GenreCrate>,
) : GenreCrateCache {

    @Autowired
    constructor() : this(TtlCache(MAX_ENTRIES))

    override fun get(genreId: String, app: MusicApp): GenreCrate? = cache.get(app to genreId)

    override fun put(genreId: String, app: MusicApp, crate: GenreCrate, ttl: Duration) =
        cache.put(app to genreId, crate, ttl)

    private companion object {
        const val MAX_ENTRIES = 1_000L
    }
}
