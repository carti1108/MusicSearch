package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.GenreCrate
import com.musicsearch.back.domain.curation.GenreCrateCache
import com.musicsearch.back.domain.track.MusicApp
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis 어댑터: 도메인 포트 [GenreCrateCache]의 구현체 (REC-001-D 크레이트 캐시). fail-open은 [RedisJsonCache]가 맡는다.
 */
@Component
class RedisGenreCrateCache(
    private val cache: RedisJsonCache,
) : GenreCrateCache {

    override fun get(genreId: String, app: MusicApp): GenreCrate? {
        val cached = cache.get(keyOf(genreId, app), CachedGenreCrateV1::class.java) ?: return null
        return try {
            cached.toDomain()
        } catch (e: IllegalArgumentException) {
            // 알 수 없는 앱·링크 종류 값 등. TTL이 지나면 사라진다
            log.warn("캐시 값을 읽을 수 없어 Miss로 처리: {}", e.javaClass.simpleName)
            null
        }
    }

    override fun put(genreId: String, app: MusicApp, crate: GenreCrate, ttl: Duration) =
        cache.put(keyOf(genreId, app), CachedGenreCrateV1.from(crate), ttl)

    private fun keyOf(genreId: String, app: MusicApp): String = "$KEY_PREFIX${app.apiValue}:$genreId"

    internal companion object {
        /** 캐시 값 모양(CachedGenreCrateV1)이 바뀌면 버전을 올린다 */
        const val KEY_PREFIX = "crate:v1:"
        private val log = LoggerFactory.getLogger(RedisGenreCrateCache::class.java)
    }
}
