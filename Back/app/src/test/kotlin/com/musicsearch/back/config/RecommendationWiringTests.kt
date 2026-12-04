package com.musicsearch.back.config

import com.musicsearch.back.MusicSearchBackApplication
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.CatalogWeatherRecommender
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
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
import kotlin.math.hypot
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

    @Test
    fun `실제 사전으로 계산한 장르 맵은 계보로 이어진 장르를 더 가깝게 놓는다`() {
        context.getBean(GetGenreMapUseCase::class.java)
        val map = context.getBean(GenreMap::class.java)
        val byId = map.nodes.associateBy { it.id }
        fun distance(a: String, b: String) = hypot(byId.getValue(a).x - byId.getValue(b).x, byId.getValue(a).y - byId.getValue(b).y)

        assertTrue(map.nodes.size >= 50)
        assertTrue(distance("shoegaze", "dream-pop") < distance("shoegaze", "k-ballad"))
        assertTrue(distance("k-pop", "k-ballad") < distance("k-pop", "post-punk"))
        assertTrue("dream-pop" in byId.getValue("shoegaze").parentIds)
    }

    @Test
    fun `장르 사전 relations가 사전에 없는 장르를 가리키면 기동에 실패한다`() {
        // 실제 사전을 그대로 두고 계보 하나만 사전 밖을 가리키게 한다 (가수 사전 검증은 통과)
        val original = javaClass.getResource("/recommendation/genre-taxonomy.json")!!.readText()
        val broken = dir.resolve("genre-taxonomy.json")
        Files.writeString(
            broken,
            original.replaceFirst(""""relations": {""", """"relations": {"pop": {"parentIds": ["ghost genre"]},"""),
        )

        val e = assertFailsWith<Exception> {
            SpringApplicationBuilder(MusicSearchBackApplication::class.java)
                .profiles("test")
                .properties(
                    "spring.main.web-application-type=none",
                    "recommendation.tables.taxonomy=$broken",
                    "recommendation.catalog-path=${dir.resolve("catalog.db")}",
                )
                .run()
                .close()
        }
        assertTrue(generateSequence<Throwable>(e) { it.cause }.any { "pop → ghost-genre" in it.message.orEmpty() })
    }
}
