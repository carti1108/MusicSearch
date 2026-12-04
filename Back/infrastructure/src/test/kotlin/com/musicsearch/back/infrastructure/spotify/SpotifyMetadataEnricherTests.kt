package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.hamcrest.Matchers.startsWith
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.ValueSource
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.client.ClientHttpRequest
import org.springframework.http.client.ClientHttpResponse
import org.springframework.test.web.client.ExpectedCount.manyTimes
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import java.net.URLDecoder
import java.time.Duration
import java.util.concurrent.atomic.AtomicInteger
import kotlin.system.measureTimeMillis
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class SpotifyMetadataEnricherTests {

    private val properties = SpotifyProperties(
        accountsUrl = "https://accounts.spotify.com",
        apiUrl = "https://api.spotify.com",
        clientId = "client-id",
        clientSecret = "client-secret",
    )
    private val builder = RestClient.builder()

    // 병렬 요청이 순서 없이 들어오므로 기대 순서를 무시한다
    private val server = MockRestServiceServer.bindTo(builder).ignoreExpectOrder(true).build()
    private val tokens = FakeTokens()

    private fun enricher(deadline: Duration = Duration.ofSeconds(3)) =
        SpotifyMetadataEnricher(properties, tokens, builder, deadline)

    private fun track(title: String, artist: String, imageUrl: String? = null) =
        Track(id = "id-$title", title = title, artist = artist, mbid = null, imageUrl = imageUrl)

    /** 모든 검색 요청을 받아, 요청 내용에 따라 응답을 만든다 */
    private fun respondTo(handler: (ClientHttpRequest) -> ClientHttpResponse) {
        server.expect(manyTimes(), requestTo(startsWith("https://api.spotify.com/v1/search"))).andRespond { handler(requireNotNull(it)) }
    }

    private fun found(artist: String, album: String = "Album", releaseDate: String = "2021-05") = withSuccess(
        """
        {"tracks": {"items": [{
          "name": "Song", "artists": [{"name": "Someone"}, {"name": "$artist"}],
          "external_urls": {"spotify": "https://open.spotify.com/track/abc"},
          "album": {"name": "$album", "album_type": "single", "release_date": "$releaseDate",
                    "images": [{"url": "https://i/640.jpg"}, {"url": "https://i/300.jpg"}, {"url": "https://i/64.jpg"}]}
        }]}}
        """.trimIndent(),
        MediaType.APPLICATION_JSON,
    )

    private fun notFound() = withSuccess("""{"tracks": {"items": []}}""", MediaType.APPLICATION_JSON)

    private fun param(request: ClientHttpRequest, name: String): String? =
        request.uri.rawQuery.split("&")
            .map { it.split("=", limit = 2) }
            .firstOrNull { it[0] == name }
            ?.let { URLDecoder.decode(it.getOrElse(1) { "" }, Charsets.UTF_8) }

    @Test
    fun `첫 결과로 이미지 앨범 발매일 링크를 채우고 id 제목 가수는 유지한다`() {
        respondTo { found(artist = "Adele").createResponse(it) }

        val original = track("Hello", "Adele", imageUrl = "https://source/xl.png")
        val enriched = enricher().enrich(listOf(original)).single()

        assertEquals(
            original.copy(
                imageUrl = "https://i/640.jpg",
                thumbnailUrl = "https://i/64.jpg",
                albumTitle = "Album",
                albumType = "single",
                releaseDate = "2021-05",
                link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
            ),
            enriched,
        )
    }

    @Test
    fun `검색어는 track artist 형식이고 큰따옴표를 제거한다`() {
        val captured = mutableListOf<ClientHttpRequest>()
        respondTo { request -> synchronized(captured) { captured += request }; notFound().createResponse(request) }

        enricher().enrich(listOf(track("Say \"Hello\"", "Ad\"ele")))

        val request = captured.single()
        assertEquals("track:\"Say Hello\" artist:\"Adele\"", param(request, "q"))
        assertEquals("track", param(request, "type"))
        assertEquals("1", param(request, "limit"))
        assertEquals("Bearer token-1", request.headers.getFirst(HttpHeaders.AUTHORIZATION))
    }

    @Test
    fun `제목의 &는 검색어 안에서 인코딩되어 다른 파라미터로 오인되지 않는다`() {
        val captured = mutableListOf<ClientHttpRequest>()
        respondTo { request -> synchronized(captured) { captured += request }; notFound().createResponse(request) }

        enricher().enrich(listOf(track("Love & War", "X")))

        val request = captured.single()
        assertEquals("track:\"Love & War\" artist:\"X\"", param(request, "q"))
        assertEquals("track", param(request, "type"))
    }

    @ParameterizedTest(name = "[{0}]")
    @ValueSource(strings = ["아일릿", "藤井 風", "Post Malone & Swae Lee", "Broccoli you too", "Adele feat. Someone"])
    fun `가수 표기가 Spotify와 달라도 첫 결과를 채택한다`(sourceArtist: String) {
        respondTo { found(artist = "ILLIT").createResponse(it) }

        val enriched = enricher().enrich(listOf(track("Magnetic", sourceArtist))).single()

        assertEquals("https://i/640.jpg", enriched.imageUrl)
    }

    @Test
    fun `0건이면 제목 꼬리를 떼고 한 번 더 찾는다`() {
        val queries = mutableListOf<String?>()
        respondTo { request ->
            val q = param(request, "q")
            synchronized(queries) { queries += q }
            (if (q == "track:\"Fast Car\" artist:\"Tracy Chapman\"") found("Tracy Chapman") else notFound()).createResponse(request)
        }

        val enriched = enricher().enrich(listOf(track("Fast Car (Mixed) [2024] - Live Version", "Tracy Chapman"))).single()

        assertEquals("https://i/640.jpg", enriched.imageUrl)
        assertEquals("Fast Car (Mixed) [2024] - Live Version", enriched.title) // 표시 제목은 원본 그대로
        assertEquals(
            listOf<String?>("track:\"Fast Car (Mixed) [2024] - Live Version\" artist:\"Tracy Chapman\"", "track:\"Fast Car\" artist:\"Tracy Chapman\""),
            queries,
        )
    }

    @Test
    fun `결과가 있으면 재검색하지 않는다`() {
        val calls = AtomicInteger()
        respondTo { calls.incrementAndGet(); found("Adele").createResponse(it) }

        enricher().enrich(listOf(track("Hello (Live)", "Adele")))

        assertEquals(1, calls.get())
    }

    @ParameterizedTest(name = "[{0}]")
    @ValueSource(strings = ["Hello", "(Intro)", "Song-Title"])
    fun `뗄 꼬리가 없거나 떼면 비는 제목은 재검색하지 않는다`(title: String) {
        val calls = AtomicInteger()
        respondTo { calls.incrementAndGet(); notFound().createResponse(it) }

        val original = track(title, "Adele")

        assertEquals(original, enricher().enrich(listOf(original)).single())
        assertEquals(1, calls.get())
    }

    @Test
    fun `검색 결과가 없으면 원본을 유지한다`() {
        respondTo { notFound().createResponse(it) }

        val original = track("Unknown", "Nobody")

        assertEquals(original, enricher().enrich(listOf(original)).single())
    }

    @Test
    fun `5xx인 곡만 원본으로 남고 순서는 유지된다`() {
        respondTo { request ->
            if (param(request, "q")!!.contains("B")) {
                withStatus(HttpStatus.SERVICE_UNAVAILABLE).createResponse(request)
            } else {
                found(artist = "Artist").createResponse(request)
            }
        }
        val input = listOf(track("A", "Artist"), track("B", "Artist"), track("C", "Artist"))

        val result = enricher().enrich(input)

        assertEquals(listOf("A", "B", "C"), result.map { it.title })
        assertEquals("https://i/640.jpg", result[0].imageUrl)
        assertEquals(input[1], result[1])
        assertEquals("https://i/640.jpg", result[2].imageUrl)
    }

    @Test
    fun `401이면 그 토큰을 버리고 1회 재발급 후 재시도한다`() {
        respondTo { request ->
            if (request.headers.getFirst(HttpHeaders.AUTHORIZATION) == "Bearer token-1") {
                withStatus(HttpStatus.UNAUTHORIZED).createResponse(request)
            } else {
                found(artist = "Adele").createResponse(request)
            }
        }

        val enriched = enricher().enrich(listOf(track("Hello", "Adele"))).single()

        assertEquals("https://i/640.jpg", enriched.imageUrl)
        assertEquals(listOf("token-1"), tokens.invalidated)
    }

    @Test
    fun `재시도도 401이면 원본을 유지한다`() {
        respondTo { withStatus(HttpStatus.UNAUTHORIZED).createResponse(it) }

        val original = track("Hello", "Adele")

        assertEquals(original, enricher().enrich(listOf(original)).single())
        assertEquals(1, tokens.invalidated.size)
    }

    @Test
    fun `토큰 발급이 실패하면 원본을 유지한다`() {
        tokens.failing = true
        val original = track("Hello", "Adele")

        assertEquals(original, enricher().enrich(listOf(original)).single())
    }

    @Test
    fun `보강 단계 상한이 지나면 끝나지 않은 곡만 원본으로 남는다`() {
        respondTo { request ->
            if (param(request, "q")!!.contains("Slow")) Thread.sleep(2_000)
            found(artist = "Artist").createResponse(request)
        }
        val input = listOf(track("Fast1", "Artist"), track("Slow", "Artist"), track("Fast2", "Artist"))

        lateinit var result: List<Track>
        val elapsedMs = measureTimeMillis { result = enricher(deadline = Duration.ofMillis(500)).enrich(input) }

        assertTrue(elapsedMs < 1_500, "상한이 적용되지 않음: ${elapsedMs}ms")
        assertEquals("https://i/640.jpg", result[0].imageUrl)
        assertEquals(input[1], result[1])
        assertEquals("https://i/640.jpg", result[2].imageUrl)
    }

    @Test
    fun `동시에 최대 8개까지만 호출한다`() {
        val inFlight = AtomicInteger()
        val maxInFlight = AtomicInteger()
        respondTo { request ->
            val now = inFlight.incrementAndGet()
            maxInFlight.accumulateAndGet(now, ::maxOf)
            try {
                Thread.sleep(100)
                found(artist = "Artist").createResponse(request)
            } finally {
                inFlight.decrementAndGet()
            }
        }
        val input = (1..20).map { track("Song$it", "Artist") }

        val result = enricher().enrich(input)

        assertTrue(maxInFlight.get() in 2..8, "동시 호출 수가 범위를 벗어남: ${maxInFlight.get()}")
        assertTrue(result.all { it.imageUrl == "https://i/640.jpg" })
    }

    @Test
    fun `빈 목록은 그대로 돌려준다`() {
        assertEquals(emptyList(), enricher().enrich(emptyList()))
    }

    /** 첫 토큰은 token-1, 거절되면 token-2를 주는 가짜 토큰 공급자 */
    private class FakeTokens : SpotifyAccessTokens {
        val invalidated = mutableListOf<String>()
        var failing = false
        private var current = "token-1"

        @Synchronized
        override fun token(): String {
            if (failing) throw SourceUnavailableException(SourceKind.METADATA, "spotify-auth", "테스트 실패")
            return current
        }

        @Synchronized
        override fun invalidate(rejected: String) {
            invalidated += rejected
            current = "token-2"
        }
    }
}
