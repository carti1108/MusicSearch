package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.search.AlbumTrack
import com.musicsearch.back.domain.search.SearchedAlbum
import com.musicsearch.back.domain.search.SearchedTrack
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.hamcrest.Matchers.startsWith
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.client.ClientHttpRequest
import org.springframework.test.web.client.ResponseCreator
import org.springframework.test.web.client.ExpectedCount.manyTimes
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import java.net.URLDecoder
import java.util.Collections
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

/** Spotify 곡·앨범 검색과 앨범 수록곡 (ARC-010, ADR-0025) */
class SpotifyMusicSearchSourceTests {

    private val properties = SpotifyProperties(
        accountsUrl = "https://accounts.spotify.com",
        apiUrl = "https://api.spotify.com",
        clientId = "client-id",
        clientSecret = "client-secret",
    )
    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).ignoreExpectOrder(true).build()
    private val tokens = FakeTokens()
    private val requests: MutableList<String> = Collections.synchronizedList(mutableListOf())
    private val source by lazy { SpotifyMusicSearchSource(properties, tokens, builder) }

    private fun respondTo(path: String, handler: (ClientHttpRequest) -> ResponseCreator) {
        server.expect(manyTimes(), requestTo(startsWith("https://api.spotify.com$path"))).andRespond {
            val request = requireNotNull(it)
            requests += URLDecoder.decode(request.uri.toString(), Charsets.UTF_8)
            handler(request).createResponse(request)
        }
    }

    private fun param(request: ClientHttpRequest, name: String): String? =
        request.uri.rawQuery.split("&").map { it.split("=", limit = 2) }
            .firstOrNull { it[0] == name }?.getOrNull(1)?.let { URLDecoder.decode(it, Charsets.UTF_8) }

    private fun trackJson(id: String) = """
        {"id": "$id", "name": "Song $id", "artists": [{"name": "Slowdive"}, {"name": "Guest"}],
         "album": {"id": "al-$id", "name": "Souvlaki", "release_date": "1993-05-17", "total_tracks": 10,
                   "album_type": "album", "images": [{"url": "https://i/640.jpg"}, {"url": "https://i/64.jpg"}]}}
    """.trimIndent()

    private fun tracksPage(ids: List<String>) =
        withSuccess("""{"tracks": {"items": [${ids.joinToString(",") { trackJson(it) }}]}}""", MediaType.APPLICATION_JSON)

    @Test
    fun `곡 20건은 10건씩 두 페이지를 받아 순서대로 합치고 겹치는 곡은 한 번만 둔다`() {
        respondTo("/v1/search") { request ->
            when (param(request, "offset")) {
                "0" -> tracksPage((1..10).map { "t$it" })
                else -> tracksPage(listOf("t10") + (11..19).map { "t$it" })
            }
        }

        val tracks = source.searchTracks("Alison", "KR", 20)

        assertEquals((1..19).map { "t$it" }, tracks.map { it.id })
        assertEquals(
            SearchedTrack(
                id = "t1", title = "Song t1", artist = "Slowdive, Guest", albumId = "al-t1", albumTitle = "Souvlaki",
                artworkUrl = "https://i/640.jpg", releaseDate = "1993-05-17",
            ),
            tracks.first(),
        )
        assertEquals(2, requests.size)
        requests.forEach { assertEquals(true, it.contains("type=track") && it.contains("limit=10") && it.contains("market=KR")) }
    }

    @Test
    fun `앨범 검색은 수록곡 수와 앨범 형태를 함께 준다`() {
        respondTo("/v1/search") {
            withSuccess(
                """{"albums": {"items": [{"id": "a1", "name": "Souvlaki", "artists": [{"name": "Slowdive"}],
                   "release_date": "1993", "total_tracks": 4, "album_type": "single", "images": [{"url": "https://i/a.jpg"}]}]}}""",
                MediaType.APPLICATION_JSON,
            )
        }

        val albums = source.searchAlbums("Souvlaki", null, 20)

        assertEquals(
            listOf(SearchedAlbum("a1", "Souvlaki", "Slowdive", "https://i/a.jpg", "1993", 4, "single")),
            albums,
        )
        requests.forEach { assertEquals(false, it.contains("market=")) }
    }

    @Test
    fun `앨범 수록곡은 한 번에 50곡까지 받는다`() {
        respondTo("/v1/albums/a1/tracks") {
            withSuccess(
                """{"items": [{"id": "s1", "name": "Alison", "artists": [{"name": "Slowdive"}]}]}""",
                MediaType.APPLICATION_JSON,
            )
        }

        val tracks = source.albumTracks("a1", "US")

        assertEquals(listOf(AlbumTrack("s1", "Alison", "Slowdive")), tracks)
        assertEquals(true, requests.single().contains("limit=50") && requests.single().contains("market=US"))
    }

    @Test
    fun `토큰이 거절되면 한 번만 새로 받아 다시 찾는다`() {
        respondTo("/v1/search") { request ->
            if (request.headers.getFirst("Authorization") == "Bearer token-1") withStatus(HttpStatus.UNAUTHORIZED)
            else tracksPage(listOf("t1"))
        }

        val tracks = source.searchTracks("Alison", null, 10)

        assertEquals(listOf("t1"), tracks.map { it.id })
        assertEquals(listOf("token-1"), tokens.invalidated)
    }

    @Test
    fun `둘째 페이지만 실패하면 첫 페이지 결과만 돌려준다`() {
        respondTo("/v1/search") { request ->
            if (param(request, "offset") == "0") tracksPage((1..10).map { "t$it" }) else withStatus(HttpStatus.SERVICE_UNAVAILABLE)
        }

        val tracks = source.searchTracks("Alison", null, 20)

        assertEquals((1..10).map { "t$it" }, tracks.map { it.id })
    }

    @Test
    fun `Spotify가 실패하면 검색 소스 사용 불가로 알린다`() {
        respondTo("/v1/search") { withStatus(HttpStatus.TOO_MANY_REQUESTS) }

        val error = assertFailsWith<SourceUnavailableException> { source.searchAlbums("Souvlaki", null, 20) }

        assertEquals(SourceKind.SEARCH, error.kind)
    }

    private class FakeTokens : SpotifyAccessTokens {
        private var issued = 1
        val invalidated = mutableListOf<String>()
        @Synchronized override fun token(): String = "token-$issued"
        @Synchronized override fun invalidate(rejected: String) {
            invalidated += rejected
            issued += 1
        }
    }
}
