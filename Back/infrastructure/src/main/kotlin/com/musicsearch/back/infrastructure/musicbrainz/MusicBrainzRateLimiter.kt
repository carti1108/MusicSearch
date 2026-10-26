package com.musicsearch.back.infrastructure.musicbrainz

import java.time.Clock
import java.time.Duration
import java.time.Instant

/**
 * MusicBrainz 호출 제한 (초당 1회, REC-001 3절). 직전 호출로부터 [minInterval]이 지나기 전이면 남은 시간만큼 기다린다.
 * 호출을 한 줄로 세우므로 여러 스레드에서 써도 제한을 넘지 않는다.
 */
class MusicBrainzRateLimiter(
    private val minInterval: Duration,
    private val clock: Clock,
    private val sleeper: (Duration) -> Unit = { Thread.sleep(it.toMillis()) },
) {
    private var nextAllowed: Instant? = null

    @Synchronized
    fun <T> call(block: () -> T): T {
        nextAllowed?.let { next ->
            val wait = Duration.between(clock.instant(), next)
            if (wait > Duration.ZERO) sleeper(wait)
        }
        nextAllowed = clock.instant().plus(minInterval)
        return block()
    }
}
