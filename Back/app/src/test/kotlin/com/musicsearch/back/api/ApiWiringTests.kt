package com.musicsearch.back.api

import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.ninjasquad.springmockk.MockkBean
import io.mockk.every
import io.mockk.verify
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import kotlin.test.Test

/**
 * 전체 Spring 컨텍스트에서 컨트롤러와 에러 핸들러가 실제로 연결되는지 확인한다 (ADR-0002).
 * UseCase만 가짜로 바꾸어 외부 API나 Redis를 건드리지 않는다.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ApiWiringTests(
    @Autowired private val mockMvc: MockMvc,
) {

    @MockkBean
    lateinit var useCase: FindSimilarTracksUseCase

    @Test
    fun `GET 요청이 컨트롤러를 거쳐 UseCase에 전달되고 JSON으로 응답한다`() {
        every { useCase.execute("Get Lucky", "Daft Punk", MusicApp.SPOTIFY) } returns SimilarTracks(
            "Get Lucky", "Daft Punk",
            listOf(Track(id = "id-1", title = "Song", artist = "Artist", mbid = null, imageUrl = null)),
        )

        mockMvc.perform(get("/api/v1/curation/similar").param("title", "Get Lucky").param("artist", "Daft Punk"))
            .andExpect(status().isOk)
            .andExpect(jsonPath("$.seed.title").value("Get Lucky"))
            .andExpect(jsonPath("$.tracks[0].title").value("Song"))

        verify(exactly = 1) { useCase.execute("Get Lucky", "Daft Punk", MusicApp.SPOTIFY) }
    }

    @Test
    fun `없는 경로는 Spring 기본 응답이 아니라 COM-008 본문으로 응답한다`() {
        mockMvc.perform(get("/api/v1/does-not-exist"))
            .andExpect(status().isNotFound)
            .andExpect(content().json("""{"code": "NOT_FOUND", "message": "요청한 기능을 찾을 수 없습니다."}""", true))
    }

    @Test
    fun `파라미터가 없으면 COM-008 본문의 400으로 응답한다`() {
        mockMvc.perform(get("/api/v1/curation/similar"))
            .andExpect(status().isBadRequest)
            .andExpect(jsonPath("$.code").value("INVALID_REQUEST"))
    }
}
