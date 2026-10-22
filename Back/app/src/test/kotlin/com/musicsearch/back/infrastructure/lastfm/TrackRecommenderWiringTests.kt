package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.track.TrackRecommender
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.Test
import kotlin.test.assertIs

/** ADR-0002: curation.recommender 설정값에 맞는 어댑터가 도메인 포트에 주입된다 */
@SpringBootTest
@ActiveProfiles("test")
class TrackRecommenderWiringTests(
    @Autowired private val trackRecommender: TrackRecommender,
) {

    @Test
    fun `curation recommender가 lastfm이면 Last fm 어댑터가 주입된다`() {
        assertIs<LastFmTrackRecommender>(trackRecommender)
    }
}
