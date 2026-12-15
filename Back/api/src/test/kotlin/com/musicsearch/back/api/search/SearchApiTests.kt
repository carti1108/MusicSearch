package com.musicsearch.back.api.search

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.search.AlbumTrack
import com.musicsearch.back.domain.search.MusicSearchSource
import com.musicsearch.back.domain.search.SearchCatalogUseCase
import com.musicsearch.back.domain.search.SearchedAlbum
import com.musicsearch.back.domain.search.SearchedTrack
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import kotlin.test.Test

/** 진짜 UseCase에 가짜 검색 소스를 꽂아 검색 API 응답과 실패 변환을 확인한다 (ARC-010, ADR-0025, COM-008) */
class SearchApiTests {

    private var failing = false

    private val source = object : MusicSearchSource {
        override fun searchTracks(query: String, market: String?, limit: Int): List<SearchedTrack> {
            if (failing) throw SourceUnavailableException(SourceKind.SEARCH, "spotify", "HTTP 429")
            return listOf(SearchedTrack("t1", "Alison", "Slowdive", "a1", "Souvlaki", "https://i/a.jpg", "1993-05-17"))
        }
        override fun searchAlbums(query: String, market: String?, limit: Int): List<SearchedAlbum> =
            listOf(SearchedAlbum("a1", "Souvlaki", "Slowdive", null, "1993", 10, "album"))
        override fun albumTracks(albumId: String, market: String?): List<AlbumTrack> =
            listOf(AlbumTrack("t1", "Alison", "Slowdive"))
    }

    private val mockMvc: MockMvc = MockMvcBuilders
        .standaloneSetup(SearchController(SearchCatalogUseCase(source)))
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    @Test
    fun `곡 검색 결과를 돌려준다`() {
        mockMvc.perform(get("/api/v1/search/tracks").param("q", "Alison").param("market", "KR"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """{"tracks": [{"id": "t1", "title": "Alison", "artist": "Slowdive", "albumId": "a1",
                       "albumTitle": "Souvlaki", "artworkUrl": "https://i/a.jpg", "releaseDate": "1993-05-17"}]}""",
                    true,
                ),
            )
    }

    @Test
    fun `앨범 검색은 수록곡 수와 앨범 형태를 함께 돌려준다`() {
        mockMvc.perform(get("/api/v1/search/albums").param("q", "Souvlaki"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """{"albums": [{"id": "a1", "title": "Souvlaki", "artist": "Slowdive", "artworkUrl": null,
                       "releaseDate": "1993", "trackCount": 10, "albumType": "album"}]}""",
                    true,
                ),
            )
    }

    @Test
    fun `앨범 수록곡을 돌려준다`() {
        mockMvc.perform(get("/api/v1/search/albums/a1/tracks"))
            .andExpect(status().isOk)
            .andExpect(content().json("""{"tracks": [{"id": "t1", "title": "Alison", "artist": "Slowdive"}]}""", true))
    }

    @Test
    fun `빈 검색어나 빠진 검색어는 400 INVALID_REQUEST다`() {
        listOf(get("/api/v1/search/tracks").param("q", " "), get("/api/v1/search/albums")).forEach { request ->
            mockMvc.perform(request)
                .andExpect(status().isBadRequest)
                .andExpect(jsonPath("$.code").value("INVALID_REQUEST"))
        }
    }

    @Test
    fun `Spotify가 실패하면 502 SEARCH_UNAVAILABLE이다`() {
        failing = true

        mockMvc.perform(get("/api/v1/search/tracks").param("q", "Alison"))
            .andExpect(status().isBadGateway)
            .andExpect(jsonPath("$.code").value("SEARCH_UNAVAILABLE"))
    }
}
