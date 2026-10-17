package com.musicsearch.back.infrastructure.cache

import com.fasterxml.jackson.databind.ObjectMapper
import com.musicsearch.back.domain.curation.CurationCache
import com.musicsearch.back.domain.curation.GridCoordinate
import com.musicsearch.back.domain.curation.WeatherCuration
import org.slf4j.LoggerFactory
import org.springframework.data.redis.core.StringRedisTemplate
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis 어댑터: 도메인 포트 [CurationCache]의 구현체 (ADR-0002, WTR-006).
 *
 * fail-open: Redis 장애나 읽을 수 없는 값은 모두 Cache Miss로, 저장 실패는 경고 로그만 남기고 무시한다.
 * 그래서 UseCase는 Redis 장애를 신경 쓰지 않는다.
 */
@Component
class RedisCurationCache(
    private val redis: StringRedisTemplate,
    private val objectMapper: ObjectMapper,
) : CurationCache {

    override fun get(coordinate: GridCoordinate): WeatherCuration? {
        val key = keyOf(coordinate)
        val json = try {
            redis.opsForValue().get(key)
        } catch (e: RuntimeException) {
            log.warn("캐시 조회 실패, Miss로 처리: {}", e.javaClass.simpleName)
            return null
        } ?: return null

        return try {
            objectMapper.readValue(json, CachedCurationV2::class.java).toDomain()
        } catch (e: Exception) {
            // 형식이 맞지 않는 값은 읽지 않는다. TTL이 지나면 사라진다
            log.warn("캐시 값을 읽을 수 없어 Miss로 처리: {}", e.javaClass.simpleName)
            null
        }
    }

    override fun put(coordinate: GridCoordinate, curation: WeatherCuration, ttl: Duration) {
        try {
            val json = objectMapper.writeValueAsString(CachedCurationV2.from(curation))
            redis.opsForValue().set(keyOf(coordinate), json, ttl)
        } catch (e: Exception) {
            // Redis 예외(RuntimeException)뿐 아니라 JSON 변환 예외(검사 예외)도 저장 실패로 보고 무시한다
            log.warn("캐시 저장 실패, 무시: {}", e.javaClass.simpleName)
        }
    }

    private fun keyOf(coordinate: GridCoordinate): String = "$KEY_PREFIX${coordinate.cacheKey()}"

    internal companion object {
        /** 캐시 값 모양(CachedCurationV2)이 바뀌면 버전을 올린다 (WTR-006). v1은 spotifyUrl이 없던 형식 */
        const val KEY_PREFIX = "curation:weather:v2:"
        private val log = LoggerFactory.getLogger(RedisCurationCache::class.java)
    }
}
