package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.domain.track.MusicApp
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis 어댑터: 도메인 포트 [SimilarTracksCache]의 구현체 (WTR-006 디깅 캐시). fail-open은 [RedisJsonCache]가 맡는다.
 */
@Component
class RedisSimilarTracksCache(
    private val cache: RedisJsonCache,
) : SimilarTracksCache {

    override fun get(seedKey: String, app: MusicApp): SimilarTracks? {
        val cached = cache.get(keyOf(seedKey, app), CachedSimilarTracksV2::class.java) ?: return null
        return try {
            cached.toDomain()
        } catch (e: IllegalArgumentException) {
            // 알 수 없는 앱·링크 종류 값 등. TTL이 지나면 사라진다
            log.warn("캐시 값을 읽을 수 없어 Miss로 처리: {}", e.javaClass.simpleName)
            null
        }
    }

    override fun put(seedKey: String, app: MusicApp, result: SimilarTracks, ttl: Duration) =
        cache.put(keyOf(seedKey, app), CachedSimilarTracksV2.from(result), ttl)

    private fun keyOf(seedKey: String, app: MusicApp): String = "$KEY_PREFIX${app.apiValue}:$seedKey"

    internal companion object {
        /** 캐시 값 모양(CachedSimilarTracksV2)이 바뀌면 버전을 올린다 (WTR-006). v1은 앱 구분 없이 spotifyUrl을 쓰던 형식 */
        const val KEY_PREFIX = "curation:similar:v2:"
        private val log = LoggerFactory.getLogger(RedisSimilarTracksCache::class.java)
    }
}
