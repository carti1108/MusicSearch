package com.musicsearch.back.domain.search

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

/** 곡·앨범 검색 요청 검증과 결과 수 (ARC-010, ADR-0025) */
class SearchCatalogUseCaseTests {

    private class RecordingSource : MusicSearchSource {
        val calls = mutableListOf<String>()
        override fun searchTracks(query: String, market: String?, limit: Int): List<SearchedTrack> {
            calls += "tracks|$query|$market|$limit"
            return emptyList()
        }
        override fun searchAlbums(query: String, market: String?, limit: Int): List<SearchedAlbum> {
            calls += "albums|$query|$market|$limit"
            return emptyList()
        }
        override fun albumTracks(albumId: String, market: String?): List<AlbumTrack> {
            calls += "albumTracks|$albumId|$market"
            return emptyList()
        }
    }

    private val source = RecordingSource()
    private val useCase = SearchCatalogUseCase(source)

    @Test
    fun `검색어 앞뒤 공백을 떼고 20건을 지역 대문자로 찾는다`() {
        useCase.tracks("  Alison ", "kr")
        useCase.albums("Souvlaki", null)

        assertEquals(listOf("tracks|Alison|KR|20", "albums|Souvlaki|null|20"), source.calls)
    }

    @Test
    fun `빈 검색어나 200자를 넘는 검색어는 잘못된 요청이다`() {
        assertFailsWith<InvalidSearchRequestException> { useCase.tracks("   ", null) }
        assertFailsWith<InvalidSearchRequestException> { useCase.albums("a".repeat(201), null) }
        assertEquals(emptyList(), source.calls)
    }

    @Test
    fun `두 글자 영문이 아닌 지역은 잘못된 요청이다`() {
        assertFailsWith<InvalidSearchRequestException> { useCase.tracks("Alison", "KOR") }
    }

    @Test
    fun `영문과 숫자가 아닌 앨범 ID는 외부로 보내지 않는다`() {
        assertFailsWith<InvalidSearchRequestException> { useCase.albumTracks("../me", null) }
        useCase.albumTracks("4aawyAB9vmqN3uQ7FjRGTy", "us")

        assertEquals(listOf("albumTracks|4aawyAB9vmqN3uQ7FjRGTy|US"), source.calls)
    }
}
