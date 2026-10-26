package com.musicsearch.back.infrastructure.catalog

import com.musicsearch.back.domain.catalog.TrackCatalog
import java.time.Clock
import java.time.Duration
import java.time.Instant

/**
 * 카탈로그에 저장된 장르 상하위 관계를 메모리에 두고 [ttl]마다 다시 읽는다.
 *
 * 장르 분류가 스냅샷을 만들 때 장르마다 DB를 읽지 않게 하려는 것이다. 수집으로 관계가 늘면 [ttl] 안에 반영된다.
 */
class CachedGenreParents(
    private val catalog: TrackCatalog,
    private val clock: Clock,
    private val ttl: Duration = Duration.ofMinutes(10),
) {
    @Volatile
    private var loaded: Pair<Instant, Map<String, Set<String>>>? = null

    fun parentsOf(genre: String): Set<String> = current()[genre].orEmpty()

    private fun current(): Map<String, Set<String>> {
        val now = clock.instant()
        loaded?.let { (at, parents) -> if (Duration.between(at, now) < ttl) return parents }
        return catalog.genreParents().also { loaded = now to it }
    }
}
