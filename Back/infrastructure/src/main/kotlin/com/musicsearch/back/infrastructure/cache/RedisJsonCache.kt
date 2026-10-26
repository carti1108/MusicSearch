package com.musicsearch.back.infrastructure.cache

import com.fasterxml.jackson.databind.ObjectMapper
import org.slf4j.LoggerFactory
import org.springframework.data.redis.core.StringRedisTemplate
import org.springframework.stereotype.Component
import java.time.Duration

/**
 * Redis에 JSON 값을 읽고 쓰는 공용 헬퍼 (WTR-006). 날씨·디깅 캐시 어댑터가 같이 쓴다.
 *
 * fail-open: Redis 장애나 읽을 수 없는 값은 모두 null(Miss)로, 저장 실패는 경고 로그만 남기고 무시한다.
 */
@Component
class RedisJsonCache(
    private val redis: StringRedisTemplate,
    private val objectMapper: ObjectMapper,
) {

    fun <T> get(key: String, type: Class<T>): T? {
        val json = try {
            redis.opsForValue().get(key)
        } catch (e: RuntimeException) {
            log.warn("캐시 조회 실패, Miss로 처리: {}", e.javaClass.simpleName)
            return null
        } ?: return null

        return try {
            objectMapper.readValue(json, type)
        } catch (e: Exception) {
            // 형식이 맞지 않는 값은 읽지 않는다. TTL이 지나면 사라진다
            log.warn("캐시 값을 읽을 수 없어 Miss로 처리: {}", e.javaClass.simpleName)
            null
        }
    }

    fun put(key: String, value: Any, ttl: Duration) {
        try {
            redis.opsForValue().set(key, objectMapper.writeValueAsString(value), ttl)
        } catch (e: Exception) {
            // Redis 예외(RuntimeException)뿐 아니라 JSON 변환 예외(검사 예외)도 저장 실패로 보고 무시한다
            log.warn("캐시 저장 실패, 무시: {}", e.javaClass.simpleName)
        }
    }

    private companion object {
        val log = LoggerFactory.getLogger(RedisJsonCache::class.java)
    }
}
