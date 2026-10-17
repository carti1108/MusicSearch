package com.musicsearch.back.config

import com.musicsearch.back.domain.curation.CurateMusicForWeatherUseCase
import com.musicsearch.back.domain.curation.CurationCache
import com.musicsearch.back.infrastructure.cache.RedisCurationCache
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.Test
import kotlin.test.assertIs
import kotlin.test.assertNotNull

/** ADR-0002: UseCase가 조립되고, 캐시 포트에 Redis 어댑터가 주입된다 */
@SpringBootTest
@ActiveProfiles("test")
class CurationWiringTests(
    @Autowired private val useCase: CurateMusicForWeatherUseCase,
    @Autowired private val cache: CurationCache,
) {

    @Test
    fun `UseCase가 조립되고 캐시 포트에 Redis 어댑터가 주입된다`() {
        assertNotNull(useCase)
        assertIs<RedisCurationCache>(cache)
    }
}
