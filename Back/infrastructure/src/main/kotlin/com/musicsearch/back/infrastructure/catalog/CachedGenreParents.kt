package com.musicsearch.back.infrastructure.catalog

import com.musicsearch.back.domain.catalog.TrackCatalog
import java.time.Clock
import java.time.Duration
import java.time.Instant

/**
 * 카탈로그에 저장된 장르 상하위 관계를 메모리에 두고 [ttl]마다 다시 읽는다.
 *
 * 장르 분류가 스냅샷을 만들 때 장르마다 DB를 읽지 않게 하려는 것이다. 수집으로 관계가 늘면 [ttl] 안에 반영된다.
 * 읽기에 실패하면 직전 값(처음이면 빈 맵)을 쓴다. 장르 분류는 부모 조회 실패를 미분류로 다룬다.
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
        // 읽기에 실패하면 직전 값을 계속 쓰고 다음 주기에 다시 읽는다
        val parents = runCatching { catalog.genreParents() }.getOrElse { loaded?.second ?: emptyMap() }
        loaded = now to parents
        return parents
    }
}
