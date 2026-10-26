package com.musicsearch.back.infrastructure.musicbrainz

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import org.hamcrest.Matchers.containsString
import org.hamcrest.Matchers.startsWith
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.ExpectedCount.times
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.header
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneOffset
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class MusicBrainzGenreSourceTests {

    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).build()
    private val userAgent = "MusicSearch/test ( https://example.com )"
    private val base = "https://mb.example.com"
    private val source = MusicBrainzGenreSource(
        builder, base, userAgent,
        MusicBrainzRateLimiter(Duration.ZERO, Clock.systemUTC(), sleeper = {}),
    )

    // 실제 응답 일부 (2026-10, Get Lucky 녹음과 Daft Punk 아티스트)
    private val recordingGenres = """
        {"id": "833f00e1", "title": "Get Lucky", "genres": [
          {"name": "Disco", "count": 6}, {"name": "funk", "count": 6}, {"name": "electronic", "count": 5},
          {"name": "pop", "count": 3}, {"name": "dance", "count": 2}, {"name": "synth-pop", "count": 2},
          {"name": "electro", "count": 1}, {"name": "house", "count": 1}
        ]}
    """.trimIndent()

    private fun json(body: String) = withSuccess(body, MediaType.APPLICATION_JSON)

    @Test
    fun `ISRC가 있으면 ISRC로 녹음을 찾아 장르를 가져온다`() {
        server.expect(requestTo("$base/ws/2/isrc/USQX91300108?fmt=json"))
            .andExpect(header("User-Agent", userAgent))
            .andRespond(json("""{"isrc": "USQX91300108", "recordings": [{"id": "833f00e1", "title": "Get Lucky"}]}"""))
        server.expect(requestTo("$base/ws/2/recording/833f00e1?inc=genres&fmt=json"))
            .andExpect(header("User-Agent", userAgent))
            .andRespond(json(recordingGenres))

        val genres = source.recordingGenres("USQX91300108", "Get Lucky", "Daft Punk")

        // 최다 득표(6)의 20% 이상, 득표순 최대 5개, 소문자
        assertEquals(setOf("disco", "funk", "electronic", "pop", "dance"), genres)
    }

    @Test
    fun `ISRC가 없으면 곡명과 아티스트로 검색해 일치 점수가 높은 녹음만 쓴다`() {
        server.expect(requestTo(startsWith("$base/ws/2/recording?query=")))
            .andExpect(requestTo(containsString("recording%3A%22Get%20Lucky%22%20AND%20artist%3A%22Daft%20Punk%22")))
            .andRespond(json("""{"recordings": [{"id": "833f00e1", "score": 100}]}"""))
        server.expect(requestTo("$base/ws/2/recording/833f00e1?inc=genres&fmt=json")).andRespond(json(recordingGenres))

        assertTrue("disco" in source.recordingGenres(null, "Get Lucky", "Daft Punk"))
    }

    @Test
    fun `검색 결과가 없거나 점수가 낮으면 빈 집합이다`() {
        server.expect(requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(json("""{"recordings": []}"""))
        server.expect(requestTo(startsWith("$base/ws/2/recording?query=")))
            .andRespond(json("""{"recordings": [{"id": "x", "score": 40}]}"""))

        assertTrue(source.recordingGenres(null, "Nothing", "Nobody").isEmpty())
        assertTrue(source.recordingGenres(null, "Nothing", "Nobody").isEmpty())
    }

    @Test
    fun `ISRC가 404면 검색으로 넘어간다`() {
        server.expect(requestTo(startsWith("$base/ws/2/isrc/"))).andRespond(withStatus(HttpStatus.NOT_FOUND))
        server.expect(requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(json("""{"recordings": []}"""))

        assertTrue(source.recordingGenres("XX0000000000", "Song", "Artist").isEmpty())
    }

    @Test
    fun `곡명의 따옴표와 앰퍼샌드는 검색어 안에서 안전하게 보낸다`() {
        server.expect(requestTo(containsString("recording%3A%22Say%20%5C%22Hi%5C%22%20%26%20Bye%22")))
            .andRespond(json("""{"recordings": []}"""))

        source.recordingGenres(null, "Say \"Hi\" & Bye", "Artist")

        server.verify()
    }

    @Test
    fun `503이면 두 번 재시도한 뒤 TRACKS 소스 실패다`() {
        server.expect(times(3), requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        val e = assertFailsWith<SourceUnavailableException> { source.recordingGenres(null, "Get Lucky", "Daft Punk") }
        assertEquals(SourceKind.TRACKS, e.kind)
        assertEquals("musicbrainz", e.source)
        server.verify()
    }

    @Test
    fun `재시도 0회로 만들면 503 한 번에 바로 실패한다`() {
        val noRetry = MusicBrainzGenreSource(
            builder, base, userAgent, MusicBrainzRateLimiter(Duration.ZERO, Clock.systemUTC(), sleeper = {}), maxRetries = 0,
        )
        server.expect(times(1), requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        assertFailsWith<SourceUnavailableException> { noRetry.recordingGenres(null, "Get Lucky", "Daft Punk") }
        server.verify()
    }

    @Test
    fun `503 뒤에 성공하면 결과를 쓴다`() {
        server.expect(requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))
        server.expect(requestTo(startsWith("$base/ws/2/recording?query="))).andRespond(json("""{"recordings": []}"""))

        assertTrue(source.recordingGenres(null, "Get Lucky", "Daft Punk").isEmpty())
    }

    @Test
    fun `장르 상하위 관계는 WS2가 주지 않아 빈 집합이다`() {
        assertTrue(source.parentGenres("shoegaze").isEmpty())
        server.verify() // 호출하지 않는다
    }

    // --- 호출 제한 ---

    private class MutableClock(var now: Instant) : Clock() {
        override fun getZone() = ZoneOffset.UTC
        override fun withZone(zone: java.time.ZoneId?) = this
        override fun instant() = now
    }

    @Test
    fun `연속 호출 사이에 최소 1초를 기다린다`() {
        val clock = MutableClock(Instant.parse("2026-10-26T00:00:00Z"))
        val waits = mutableListOf<Duration>()
        val limiter = MusicBrainzRateLimiter(Duration.ofSeconds(1), clock, sleeper = { waits += it; clock.now = clock.now.plus(it) })

        limiter.call { }
        clock.now = clock.now.plusMillis(300)
        limiter.call { }
        clock.now = clock.now.plusSeconds(5)
        limiter.call { }

        assertEquals(listOf(Duration.ofMillis(700)), waits)
    }
}
