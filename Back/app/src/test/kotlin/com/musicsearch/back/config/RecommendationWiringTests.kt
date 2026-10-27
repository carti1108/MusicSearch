package com.musicsearch.back.config

import com.musicsearch.back.MusicSearchBackApplication
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.CatalogWeatherRecommender
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.track.TrackRecommender
import org.junit.jupiter.api.io.TempDir
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.builder.SpringApplicationBuilder
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.ApplicationContext
import org.springframework.test.context.ActiveProfiles
import java.nio.file.Files
import java.nio.file.Path
import kotlin.test.Test
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertTrue

/** ADR-0002: curation.recommender가 catalog면 자체 엔진이 날씨 추천 포트에 주입되고, 디깅·수집 빈이 조립된다 */
@SpringBootTest(properties = ["curation.recommender=catalog"])
@ActiveProfiles("test")
class RecommendationWiringTests(
    @Autowired private val trackRecommender: TrackRecommender,
    @Autowired private val context: ApplicationContext,
) {

    @TempDir
    lateinit var dir: Path

    @Test
    fun `curation recommender가 catalog면 CatalogWeatherRecommender가 주입된다`() {
        assertIs<CatalogWeatherRecommender>(trackRecommender)
    }

    @Test
    fun `SimilarTrackRecommender와 RefreshCatalogUseCase가 빈으로 등록된다`() {
        context.getBean(SimilarTrackRecommender::class.java)
        context.getBean(RefreshCatalogUseCase::class.java)
        context.getBean(FindSimilarTracksUseCase::class.java)
        context.getBean(ArtistProfileRegistry::class.java)
    }

    @Test
    fun `표 파일이 형식에 맞지 않으면 기동에 실패한다`() {
        val broken = dir.resolve("weather-mood.json")
        Files.writeString(broken, """{"conditions": {"RAIN": {"calm": 1.0}}}""")

        val e = assertFailsWith<Exception> {
            SpringApplicationBuilder(MusicSearchBackApplication::class.java)
                .profiles("test")
                .properties(
                    "spring.main.web-application-type=none",
                    "curation.recommender=catalog",
                    "recommendation.tables.weather=$broken",
                    "recommendation.catalog-path=${dir.resolve("catalog.db")}",
                )
                .run()
                .close()
        }
        assertTrue(generateSequence<Throwable>(e) { it.cause }.any { "날씨 상태 누락" in it.message.orEmpty() })
    }
}
