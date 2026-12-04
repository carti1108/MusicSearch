package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.CurationCache
import com.musicsearch.back.domain.curation.GridCoordinate
import com.musicsearch.back.domain.curation.WeatherCuration
import com.musicsearch.back.domain.track.MusicApp
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis 어댑터: 도메인 포트 [CurationCache]의 구현체 (ADR-0002, WTR-006).
 *
 * fail-open은 [RedisJsonCache]가 맡는다. 그래서 UseCase는 Redis 장애를 신경 쓰지 않는다.
 */
@Component
class RedisCurationCache(
    private val cache: RedisJsonCache,
) : CurationCache {

    override fun get(coordinate: GridCoordinate, app: MusicApp): WeatherCuration? {
        val cached = cache.get(keyOf(coordinate, app), CachedCurationV3::class.java) ?: return null
        return try {
            cached.toDomain()
        } catch (e: IllegalArgumentException) {
            // 알 수 없는 날씨 상태 값 등. TTL이 지나면 사라진다
            log.warn("캐시 값을 읽을 수 없어 Miss로 처리: {}", e.javaClass.simpleName)
            null
        }
    }

    override fun put(coordinate: GridCoordinate, app: MusicApp, curation: WeatherCuration, ttl: Duration) =
        cache.put(keyOf(coordinate, app), CachedCurationV3.from(curation), ttl)

    private fun keyOf(coordinate: GridCoordinate, app: MusicApp): String = "$KEY_PREFIX${app.apiValue}:${coordinate.cacheKey()}"

    internal companion object {
        /** 캐시 값 모양(CachedCurationV3)이 바뀌면 버전을 올린다 (WTR-006). v2는 앱 구분 없이 spotifyUrl을 쓰던 형식 */
        const val KEY_PREFIX = "curation:weather:v3:"
        private val log = LoggerFactory.getLogger(RedisCurationCache::class.java)
    }
}
