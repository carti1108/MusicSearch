package com.musicsearch.back.infrastructure.cache

import com.github.benmanes.caffeine.cache.Cache
import com.github.benmanes.caffeine.cache.Caffeine
import com.github.benmanes.caffeine.cache.Expiry
import com.github.benmanes.caffeine.cache.Ticker
import java.time.Duration

/**
 * 항목마다 TTL을 주는 서버 인메모리 캐시 (ADR-0017). 캐시 어댑터가 쓴다.
 *
 * 읽어도 TTL은 늘어나지 않고, 다시 저장하면 그 TTL로 새로 센다. [maxEntries]를 넘으면 잘 안 쓰는 항목부터 지운다.
 * 값은 불변 도메인 객체를 그대로 저장한다 (직렬화 없음).
 *
 * @param ticker 테스트에서 시간을 움직이려고 주입한다
 */
internal class TtlCache<K : Any, V : Any>(
    maxEntries: Long,
    ticker: Ticker = Ticker.systemTicker(),
) {
    private class Entry<V>(val value: V, val ttl: Duration)

    private val cache: Cache<K, Entry<V>> = Caffeine.newBuilder()
        .maximumSize(maxEntries)
        .ticker(ticker)
        // 정리를 호출한 스레드에서 바로 해 상한이 늦게 지켜지지 않게 한다
        .executor(Runnable::run)
        .expireAfter(TtlPerEntry<K, V>())
        .build()

    fun get(key: K): V? = cache.getIfPresent(key)?.value

    fun put(key: K, value: V, ttl: Duration) = cache.put(key, Entry(value, ttl))

    private class TtlPerEntry<K : Any, V> : Expiry<K, Entry<V>> {
        override fun expireAfterCreate(key: K, value: Entry<V>, currentTime: Long): Long = value.ttl.toNanos()

        override fun expireAfterUpdate(key: K, value: Entry<V>, currentTime: Long, currentDuration: Long): Long =
            value.ttl.toNanos()

        override fun expireAfterRead(key: K, value: Entry<V>, currentTime: Long, currentDuration: Long): Long =
            currentDuration
    }
}
