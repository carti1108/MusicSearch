package com.musicsearch.back.config

import com.musicsearch.back.domain.recommendation.CatalogWeatherRecommender
import com.musicsearch.back.domain.track.TrackRecommender
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.Test
import kotlin.test.assertIs

/** REC-001, ADR-0010: curation.recommender를 정하지 않아도 날씨 추천은 자체 엔진이다 */
@SpringBootTest
@ActiveProfiles("test")
class DefaultRecommenderWiringTests(
    @Autowired private val trackRecommender: TrackRecommender,
) {

    @Test
    fun `설정이 없어도 CatalogWeatherRecommender가 주입된다`() {
        assertIs<CatalogWeatherRecommender>(trackRecommender)
    }
}
