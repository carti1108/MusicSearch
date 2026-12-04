package com.musicsearch.back.api.genre

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.curation.GenreCrate
import com.musicsearch.back.domain.curation.GenreCrateCache
import com.musicsearch.back.domain.curation.GetGenreCrateUseCase
import com.musicsearch.back.domain.curation.TrackEnrichment
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import java.time.Duration
import kotlin.random.Random
import kotlin.test.Test

/** 서버를 띄우지 않고 진짜 UseCase에 가짜 포트를 꽂아 크레이트 API의 응답과 실패 변환을 확인한다 (COM-008) */
class GenreCrateApiTests {

    private val settings = RecommendationSettings(randomize = false)
    private val vectorizer = TrackVectorizer(object : GenreTaxonomy { override fun categoryOf(genre: String): String? = null }, settings)
    private val graph = GenreGraph(listOf(GenreNode("french-house", "French House", "electronic"), GenreNode("jazz", "Jazz", "jazz")))
    private val enricher = object : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY
        override fun enrich(tracks: List<Track>): List<Track> = tracks.map { it.copy(imageUrl = "https://i/${it.title}.jpg") }
    }
    private val noCache = object : GenreCrateCache {
        override fun get(genreId: String, app: MusicApp): GenreCrate? = null
        override fun put(genreId: String, app: MusicApp, crate: GenreCrate, ttl: Duration) = Unit
    }
    private val catalog = listOf(
        CatalogTrack("isrc:A", "Get Lucky", "Daft Punk", "A", null, "2013-04-19", setOf("french house"), 0.0, "617154241", "Random Access Memories"),
        CatalogTrack("isrc:J", "So What", "Miles Davis", "J", null, null, setOf("jazz"), 0.0),
    )

    private fun mockMvc(tracks: List<CatalogTrack> = catalog): MockMvc = MockMvcBuilders
        .standaloneSetup(
            GenreCrateController(
                GetGenreCrateUseCase(
                    graph, CatalogSnapshotHolder(CatalogSnapshot(tracks, vectorizer)), TrackSelector(settings, Random(0)),
                    settings, TrackEnrichment(listOf(enricher)), noCache,
                ),
            ),
        )
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    @Test
    fun `장르와 대표 앨범과 곡 목록을 돌려준다`() {
        mockMvc().perform(get("/api/v1/genres/french-house/crate"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """
                    {"genre": {"id": "french-house", "displayName": "French House"},
                     "albums": [{"id": "617154241", "title": "Random Access Memories", "artist": "Daft Punk",
                       "imageUrl": "https://i/Get Lucky.jpg"}]}
                    """.trimIndent(),
                ),
            )
            .andExpect(jsonPath("$.tracks.length()").value(1))
            .andExpect(jsonPath("$.tracks[0].title").value("Get Lucky"))
            .andExpect(jsonPath("$.tracks[0].link.kind").value("search"))
    }

    @Test
    fun `장르 id가 공백이거나 100자를 넘거나 app을 모르면 400 INVALID_REQUEST다`() {
        listOf(
            get("/api/v1/genres/{id}/crate", " "),
            get("/api/v1/genres/{id}/crate", "a".repeat(101)),
            get("/api/v1/genres/french-house/crate").param("app", "tidal"),
        ).forEach { request ->
            mockMvc().perform(request)
                .andExpect(status().isBadRequest)
                .andExpect(jsonPath("$.code").value("INVALID_REQUEST"))
        }
    }

    @Test
    fun `장르 사전에 없으면 404 GENRE_NOT_FOUND다`() {
        mockMvc().perform(get("/api/v1/genres/vaporwave/crate"))
            .andExpect(status().isNotFound)
            .andExpect(content().json("""{"code": "GENRE_NOT_FOUND", "message": "요청한 장르를 찾을 수 없습니다."}""", true))
    }

    @Test
    fun `그 장르 곡이 0곡이면 502 TRACKS_UNAVAILABLE이다`() {
        mockMvc(catalog.drop(1)).perform(get("/api/v1/genres/french-house/crate"))
            .andExpect(status().isBadGateway)
            .andExpect(jsonPath("$.code").value("TRACKS_UNAVAILABLE"))
    }
}
