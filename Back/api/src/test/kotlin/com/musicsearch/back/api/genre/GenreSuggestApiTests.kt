package com.musicsearch.back.api.genre

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.catalog.GenreOverride
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.recommendation.ArtistProfile
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.SuggestTrackGenresUseCase
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import org.springframework.http.MediaType
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import kotlin.test.Test

/** 서버를 띄우지 않고 진짜 UseCase에 가짜 포트를 꽂아 장르 제안 API의 응답과 실패 변환을 확인한다 (REC-001-E, COM-008) */
class GenreSuggestApiTests {

    private val vectorizer = TrackVectorizer(
        object : GenreTaxonomy { override fun categoryOf(genre: String): String? = null },
        RecommendationSettings(),
    )
    private val noOverrides = object : GenreOverrides {
        override fun genresOf(title: String, artist: String): Set<String> = emptySet()
        override fun all(): List<GenreOverride> = emptyList()
    }
    private val noItunes = GenreSource { _, _, _ -> emptySet() }

    private val mockMvc: MockMvc = MockMvcBuilders
        .standaloneSetup(
            GenreSuggestController(
                SuggestTrackGenresUseCase(
                    GenreGraph(listOf(GenreNode("french-house", "French House", "electronic"))),
                    CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer)),
                    noOverrides,
                    ArtistProfileRegistry(listOf(ArtistProfile("Daft Punk", genres = setOf("french house")))),
                    noItunes,
                ),
            ),
        )
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    private fun suggest(body: String) = mockMvc.perform(post("/api/v1/genres/suggest").contentType(MediaType.APPLICATION_JSON).content(body))

    @Test
    fun `제안한 세부장르를 id·이름·대분류로 돌려준다`() {
        suggest("""{"title": "Get Lucky", "artist": "Daft Punk"}""")
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """{"suggestedGenres": [{"id": "french-house", "displayName": "French House", "categoryId": "electronic"}]}""",
                    true,
                ),
            )
    }

    @Test
    fun `어디에도 없으면 200과 빈 목록이다`() {
        suggest("""{"title": "Unknown", "artist": "Nobody"}""")
            .andExpect(status().isOk)
            .andExpect(content().json("""{"suggestedGenres": []}""", true))
    }

    @Test
    fun `공백, 200자 초과, 빠진 필드, 깨진 JSON은 400 INVALID_REQUEST다`() {
        listOf(
            """{"title": " ", "artist": "Daft Punk"}""",
            """{"title": "${"a".repeat(201)}", "artist": "Daft Punk"}""",
            """{"title": "Get Lucky"}""",
            """{not json""",
        ).forEach { body ->
            suggest(body)
                .andExpect(status().isBadRequest)
                .andExpect(jsonPath("$.code").value("INVALID_REQUEST"))
        }
    }
}
