package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.curation.SimilarTracksCache
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis 어댑터: 도메인 포트 [SimilarTracksCache]의 구현체 (WTR-006 디깅 캐시). fail-open은 [RedisJsonCache]가 맡는다.
 */
@Component
class RedisSimilarTracksCache(
    private val cache: RedisJsonCache,
) : SimilarTracksCache {

    override fun get(seedKey: String): SimilarTracks? =
        cache.get(KEY_PREFIX + seedKey, CachedSimilarTracksV1::class.java)?.toDomain()

    override fun put(seedKey: String, result: SimilarTracks, ttl: Duration) =
        cache.put(KEY_PREFIX + seedKey, CachedSimilarTracksV1.from(result), ttl)

    internal companion object {
        /** 캐시 값 모양(CachedSimilarTracksV1)이 바뀌면 버전을 올린다 (WTR-006) */
        const val KEY_PREFIX = "curation:similar:v1:"
    }
}
