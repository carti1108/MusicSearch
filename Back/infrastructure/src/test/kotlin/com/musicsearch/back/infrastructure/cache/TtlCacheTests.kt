package com.musicsearch.back.infrastructure.cache

import com.github.benmanes.caffeine.cache.Ticker
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class TtlCacheTests {

    private class FakeTicker : Ticker {
        var nanos = 0L
        override fun read(): Long = nanos
        fun advance(duration: Duration) {
            nanos += duration.toNanos()
        }
    }

    private val ticker = FakeTicker()

    @Test
    fun `항목마다 준 TTL이 지나면 Miss다`() {
        val cache = TtlCache<String, String>(maxEntries = 10, ticker = ticker)
        cache.put("long", "a", Duration.ofMinutes(30))
        cache.put("short", "b", Duration.ofMinutes(5))

        ticker.advance(Duration.ofMinutes(5))
        assertEquals("a", cache.get("long"))
        assertNull(cache.get("short"))

        ticker.advance(Duration.ofMinutes(25))
        assertNull(cache.get("long"))
    }

    @Test
    fun `읽어도 TTL은 늘어나지 않고 다시 저장하면 새 TTL을 쓴다`() {
        val cache = TtlCache<String, String>(maxEntries = 10, ticker = ticker)
        cache.put("k", "old", Duration.ofMinutes(30))
        ticker.advance(Duration.ofMinutes(20))
        cache.get("k")
        cache.put("k", "new", Duration.ofMinutes(5))

        ticker.advance(Duration.ofMinutes(4))
        assertEquals("new", cache.get("k"))
        ticker.advance(Duration.ofMinutes(1))
        assertNull(cache.get("k"))
    }

    @Test
    fun `상한을 넘으면 항목을 지워 상한 안으로 유지한다`() {
        val cache = TtlCache<Int, Int>(maxEntries = 2, ticker = ticker)

        (1..5).forEach { cache.put(it, it, Duration.ofMinutes(30)) }

        assertEquals(2, (1..5).count { cache.get(it) != null })
    }
}
