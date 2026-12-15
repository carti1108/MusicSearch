package com.musicsearch.back.config

import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.infrastructure.cache.InMemorySimilarTracksCache
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.Test
import kotlin.test.assertIs
import kotlin.test.assertNotNull

/** ADR-0002: UseCase가 조립되고, 캐시 포트에 인메모리 어댑터가 주입된다 */
@SpringBootTest
@ActiveProfiles("test")
class CurationWiringTests(
    @Autowired private val useCase: FindSimilarTracksUseCase,
    @Autowired private val cache: SimilarTracksCache,
) {

    @Test
    fun `UseCase가 조립되고 캐시 포트에 인메모리 어댑터가 주입된다`() {
        assertNotNull(useCase)
        assertIs<InMemorySimilarTracksCache>(cache)
    }
}
