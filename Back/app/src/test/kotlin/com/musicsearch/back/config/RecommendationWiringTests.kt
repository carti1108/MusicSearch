package com.musicsearch.back.config

import com.musicsearch.back.MusicSearchBackApplication
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.SuggestTrackGenresUseCase
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.fasterxml.jackson.databind.ObjectMapper
import com.fasterxml.jackson.databind.node.ObjectNode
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
import kotlin.test.assertTrue

/** ADR-0002: 자체 엔진의 디깅·수집·장르 맵 빈이 조립된다 */
@SpringBootTest
@ActiveProfiles("test")
class RecommendationWiringTests(
    @Autowired private val context: ApplicationContext,
) {

    @TempDir
    lateinit var dir: Path

    @Test
    fun `SimilarTrackRecommender와 RefreshCatalogUseCase가 빈으로 등록된다`() {
        context.getBean(SimilarTrackRecommender::class.java)
        context.getBean(RefreshCatalogUseCase::class.java)
        context.getBean(FindSimilarTracksUseCase::class.java)
        context.getBean(ArtistProfileRegistry::class.java)
        context.getBean(SuggestTrackGenresUseCase::class.java)
    }

    @Test
    fun `표 파일이 형식에 맞지 않으면 기동에 실패한다`() {
        // 폐기된 vibes 키가 남은 가수 사전 (ADR-0014)
        val broken = dir.resolve("seed-artists.json")
        Files.writeString(broken, """{"artists": [{"name": "A", "vibes": ["vibe:warm-analog"]}]}""")

        val e = assertFailsWith<Exception> {
            SpringApplicationBuilder(MusicSearchBackApplication::class.java)
                .profiles("test")
                .properties(
                    "spring.main.web-application-type=none",
                    "recommendation.tables.seed-artists=$broken",
                    "recommendation.catalog-path=${dir.resolve("catalog.db")}",
                )
                .run()
                .close()
        }
        assertTrue(generateSequence<Throwable>(e) { it.cause }.any { "추천 표 파일을 읽을 수 없음" in it.message.orEmpty() })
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
    fun `실제 사전의 모든 대분류는 장르 맵에 세부장르가 있다`() {
        val categories = context.getBean(GenreTaxonomyTable::class.java).categories
        val mapped = context.getBean(GenreMap::class.java).nodes.map { it.categoryId }.toSet()

        assertTrue("rnb" in categories)
        assertTrue(categories.all { it in mapped }, "지도에 없는 대분류: ${categories - mapped}")
    }

    @Test
    fun `좌표를 만든 뒤 가수 사전이 바뀌면 기동에 실패한다`() {
        // 내용은 같고 끝에 줄바꿈만 더한 가수 사전 (해시만 달라진다)
        val original = javaClass.getResource("/recommendation/seed-artists.json")!!.readText()
        val changed = dir.resolve("seed-artists.json")
        Files.writeString(changed, original + "\n")

        val e = assertFailsWith<Exception> {
            SpringApplicationBuilder(MusicSearchBackApplication::class.java)
                .profiles("test")
                .properties(
                    "spring.main.web-application-type=none",
                    "recommendation.tables.seed-artists=$changed",
                    "recommendation.catalog-path=${dir.resolve("catalog.db")}",
                )
                .run()
                .close()
        }
        assertTrue(generateSequence<Throwable>(e) { it.cause }.any { "buildGenreLayout" in it.message.orEmpty() })
    }

    @Test
    fun `장르 사전 relations가 사전에 없는 장르를 가리키면 기동에 실패한다`() {
        // 실제 사전을 그대로 두고 계보 하나만 사전 밖을 가리키게 한다 (가수 사전 검증은 통과)
        val original = javaClass.getResource("/recommendation/genre-taxonomy.json")!!.readText()
        val broken = dir.resolve("genre-taxonomy.json")
        val mapper = ObjectMapper()
        val taxonomy = mapper.readTree(original) as ObjectNode
        val pop = taxonomy.withObject("relations").withObject("pop")
        pop.withArray("parentIds").add("ghost genre")
        Files.writeString(broken, mapper.writeValueAsString(taxonomy))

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
