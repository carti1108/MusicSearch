package com.musicsearch.back.infrastructure.spotify

import com.fasterxml.jackson.annotation.JsonProperty
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.stereotype.Component
import org.springframework.util.LinkedMultiValueMap
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException
import java.time.Clock
import java.time.Duration
import java.time.Instant

/**
 * Spotify Client Credentials 토큰을 메모리에 보관하고 만료 60초 전에 갱신한다 (COM-007).
 *
 * 동시 갱신은 잠금 + 이중 확인으로 1회로 묶는다. 시간은 [Clock]으로 주입받아 테스트에서 시계를 앞으로 돌린다.
 */
@Component
class SpotifyTokenProvider internal constructor(
    private val properties: SpotifyProperties,
    restClientBuilder: RestClient.Builder,
    private val clock: Clock,
) : SpotifyAccessTokens {

    @Autowired
    constructor(properties: SpotifyProperties, restClientBuilder: RestClient.Builder) :
        this(properties, restClientBuilder, Clock.systemUTC())

    private val restClient: RestClient = restClientBuilder.baseUrl(properties.accountsUrl).build()
    private val lock = Any()

    @Volatile
    private var cached: CachedToken? = null

    override fun token(): String {
        // 1. 잠금 없이 확인: 대부분의 요청은 여기서 끝난다
        cached?.takeIf { it.isUsable() }?.let { return it.value }
        synchronized(lock) {
            // 2. 잠금 안에서 다시 확인: 기다리는 동안 다른 스레드가 이미 발급했을 수 있다
            cached?.takeIf { it.isUsable() }?.let { return it.value }
            val issued = issue()
            cached = issued
            return issued.value
        }
    }

    override fun invalidate(rejected: String) {
        synchronized(lock) {
            // 그 사이 다른 스레드가 새 토큰을 받아 왔다면 그 토큰은 지우지 않는다
            if (cached?.value == rejected) cached = null
        }
    }

    private fun CachedToken.isUsable(): Boolean = clock.instant().isBefore(refreshAt)

    private fun issue(): CachedToken {
        val form = LinkedMultiValueMap<String, String>().apply { add("grant_type", "client_credentials") }
        val response = try {
            restClient.post()
                .uri(TOKEN_PATH)
                .headers { it.setBasicAuth(properties.clientId, properties.clientSecret) }
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(form)
                .retrieve()
                .body(SpotifyTokenResponse::class.java)
        } catch (e: RestClientResponseException) {
            throw failure("HTTP ${e.statusCode.value()}")
        } catch (e: RestClientException) {
            throw failure(e.javaClass.simpleName)
        }

        val body = response ?: throw failure("빈 응답")
        val token = body.accessToken?.takeIf { it.isNotBlank() } ?: throw failure("토큰 없음")
        val lifetime = Duration.ofSeconds(body.expiresIn ?: 0)
        return CachedToken(token, refreshAt = clock.instant().plus(lifetime).minus(REFRESH_LEEWAY))
    }

    // Basic 헤더(Client Secret)와 토큰 값은 로그에 남기지 않는다 (COM-005)
    private fun failure(reason: String): SourceUnavailableException {
        log.warn("Spotify 토큰 발급 실패: {}", reason)
        return SourceUnavailableException(SourceKind.METADATA, SOURCE, reason)
    }

    // 토큰 값이 toString으로 새지 않도록 data class를 쓰지 않는다
    private class CachedToken(val value: String, val refreshAt: Instant)

    private companion object {
        const val SOURCE = "spotify-auth"
        const val TOKEN_PATH = "/api/token"
        val REFRESH_LEEWAY: Duration = Duration.ofSeconds(60)
        val log = LoggerFactory.getLogger(SpotifyTokenProvider::class.java)
    }
}

/** Spotify `/api/token` 응답 (토큰 값이 toString으로 새지 않도록 data class를 쓰지 않는다) */
internal class SpotifyTokenResponse(
    @JsonProperty("access_token") val accessToken: String? = null,
    @JsonProperty("expires_in") val expiresIn: Long? = null,
)
