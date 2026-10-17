package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpMethod
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.ExpectedCount.once
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.content
import org.springframework.test.web.client.match.MockRestRequestMatchers.header
import org.springframework.test.web.client.match.MockRestRequestMatchers.method
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset
import java.util.Base64
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse

class SpotifyTokenProviderTests {

    private val tokenUrl = "https://accounts.spotify.com/api/token"
    private val clock = MutableClock(Instant.parse("2026-10-17T00:00:00Z"))
    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).build()
    private val provider = SpotifyTokenProvider(
        SpotifyProperties(
            accountsUrl = "https://accounts.spotify.com",
            apiUrl = "https://api.spotify.com",
            clientId = "client-id",
            clientSecret = "client-secret",
        ),
        builder,
        clock,
    )

    private fun tokenJson(token: String, expiresIn: Long = 3600) =
        """{"access_token": "$token", "token_type": "Bearer", "expires_in": $expiresIn}"""

    private fun expectIssue(token: String) {
        server.expect(once(), requestTo(tokenUrl))
            .andExpect(method(HttpMethod.POST))
            .andRespond(withSuccess(tokenJson(token), MediaType.APPLICATION_JSON))
    }

    @Test
    fun `처음 요청하면 Basic 인증과 client_credentials로 발급한다`() {
        val basic = "Basic " + Base64.getEncoder().encodeToString("client-id:client-secret".toByteArray())
        server.expect(once(), requestTo(tokenUrl))
            .andExpect(method(HttpMethod.POST))
            .andExpect(header(HttpHeaders.AUTHORIZATION, basic))
            .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_FORM_URLENCODED))
            .andExpect(content().formDataContains(mapOf("grant_type" to "client_credentials")))
            .andRespond(withSuccess(tokenJson("token-1"), MediaType.APPLICATION_JSON))

        assertEquals("token-1", provider.token())
        server.verify()
    }

    @Test
    fun `만료 60초 전까지는 같은 토큰을 재사용한다`() {
        expectIssue("token-1")

        provider.token()
        clock.advance(Duration.ofSeconds(3600 - 60 - 1))
        assertEquals("token-1", provider.token())

        server.verify() // 발급 요청은 1회뿐
    }

    @Test
    fun `만료 60초 전이 되면 새로 발급한다`() {
        expectIssue("token-1")
        expectIssue("token-2")

        assertEquals("token-1", provider.token())
        clock.advance(Duration.ofSeconds(3600 - 60))
        assertEquals("token-2", provider.token())

        server.verify()
    }

    @Test
    fun `동시에 여러 요청이 와도 발급은 한 번만 한다`() {
        server.expect(once(), requestTo(tokenUrl))
            .andRespond { request ->
                Thread.sleep(300) // 발급이 느린 동안 다른 스레드들이 몰려오게 한다
                withSuccess(tokenJson("token-1"), MediaType.APPLICATION_JSON).createResponse(request)
            }

        val start = CountDownLatch(1)
        val pool = Executors.newFixedThreadPool(8)
        val futures = (1..8).map { pool.submit<String> { start.await(); provider.token() } }
        start.countDown()

        val tokens = futures.map { it.get(5, TimeUnit.SECONDS) }
        pool.shutdown()

        assertEquals(List(8) { "token-1" }, tokens)
        server.verify() // 두 번째 발급 요청이 있었다면 여기서 실패한다
    }

    @Test
    fun `거절된 토큰과 같을 때만 버리고, 다음 요청에서 새로 발급한다`() {
        expectIssue("token-1")
        expectIssue("token-2")

        provider.token()
        provider.invalidate("other-token") // 다른 토큰이면 무시
        assertEquals("token-1", provider.token())

        provider.invalidate("token-1")
        assertEquals("token-2", provider.token())

        server.verify()
    }

    @Test
    fun `발급이 실패하면 도메인 에러가 되고 메시지에 시크릿이 없다`() {
        server.expect(once(), requestTo(tokenUrl)).andRespond(withStatus(HttpStatus.UNAUTHORIZED))

        val e = assertFailsWith<SourceUnavailableException> { provider.token() }

        assertEquals("spotify-auth", e.source)
        assertFalse(e.message!!.contains("client-secret"), "예외 메시지에 시크릿이 노출되면 안 된다 (COM-005)")
    }

    /** 테스트에서 시간을 직접 앞으로 돌리는 시계 */
    private class MutableClock(private var now: Instant) : Clock() {
        override fun getZone(): ZoneId = ZoneOffset.UTC
        override fun withZone(zone: ZoneId?): Clock = this
        override fun instant(): Instant = now
        fun advance(duration: Duration) {
            now = now.plus(duration)
        }
    }
}
