package com.musicsearch.back.api.genre

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GenreMapNode
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import kotlin.test.Test

/** 서버를 띄우지 않고 진짜 UseCase에 미리 계산된 지도를 꽂아 응답 형식과 0건 실패 변환을 확인한다 */
class GenreMapApiTests {

    private fun mockMvc(map: GenreMap): MockMvc = MockMvcBuilders
        .standaloneSetup(GenreMapController(GetGenreMapUseCase(map)))
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    @Test
    fun `세부장르마다 좌표와 계보 인접 목록을 돌려준다`() {
        val map = GenreMap(
            listOf(
                GenreMapNode("dream-pop", "dream pop", "pop", -0.5, 1.0, emptyList(), listOf("shoegaze")),
                GenreMapNode("shoegaze", "shoegaze", "indie", 0.25, -1.0, listOf("dream-pop"), listOf("dream-pop")),
            ),
        )

        mockMvc(map).perform(get("/api/v1/genres/map"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """
                    {"genres": [
                      {"id": "dream-pop", "displayName": "dream pop", "categoryId": "pop", "x": -0.5, "y": 1.0,
                       "parentIds": [], "neighborIds": ["shoegaze"]},
                      {"id": "shoegaze", "displayName": "shoegaze", "categoryId": "indie", "x": 0.25, "y": -1.0,
                       "parentIds": ["dream-pop"], "neighborIds": ["dream-pop"]}
                    ]}
                    """.trimIndent(),
                    true,
                ),
            )
    }

    @Test
    fun `활성 세부장르가 0건이면 502 TRACKS_UNAVAILABLE이다`() {
        mockMvc(GenreMap(emptyList())).perform(get("/api/v1/genres/map"))
            .andExpect(status().isBadGateway)
            .andExpect(content().json("""{"code": "TRACKS_UNAVAILABLE"}"""))
    }
}
