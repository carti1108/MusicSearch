package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.track.TrackMetadataEnricher
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.Test
import kotlin.test.assertIs

/** ADR-0002: 도메인 포트에 Spotify 어댑터가, 어댑터에는 토큰 공급자가 주입된다 */
@SpringBootTest
@ActiveProfiles("test")
class SpotifyWiringTests(
    @Autowired private val enricher: TrackMetadataEnricher,
    @Autowired private val tokens: SpotifyAccessTokens,
) {

    @Test
    fun `메타데이터 보강 포트에 Spotify 어댑터가 주입된다`() {
        assertIs<SpotifyMetadataEnricher>(enricher)
        assertIs<SpotifyTokenProvider>(tokens)
    }
}
