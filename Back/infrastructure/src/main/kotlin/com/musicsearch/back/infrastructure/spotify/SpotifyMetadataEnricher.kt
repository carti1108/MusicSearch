package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException
import java.time.Duration
import java.util.concurrent.Callable
import java.util.concurrent.ExecutionException
import java.util.concurrent.Executors
import java.util.concurrent.Future
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit

/**
 * Spotify 어댑터: 도메인 포트 [TrackMetadataEnricher]의 구현체 (ADR-0002, WTR-011).
 *
 * 곡마다 가상 스레드를 하나씩 쓰되 세마포어로 동시에 최대 8개까지만 호출하고,
 * 보강 단계 전체는 3초로 제한한다. 시간 안에 못 끝난 곡과 실패한 곡은 원본 그대로 둔다.
 * `spotify.enrichment-enabled=false`면 빈으로 만들지 않아 Spotify 이미지 없이 검색 링크만 응답한다 (WTR-011, ADR-0013).
 */
@Component
@ConditionalOnProperty(prefix = "spotify", name = ["enrichment-enabled"], havingValue = "true", matchIfMissing = true)
class SpotifyMetadataEnricher internal constructor(
    properties: SpotifyProperties,
    private val tokens: SpotifyAccessTokens,
    restClientBuilder: RestClient.Builder,
    private val deadline: Duration,
) : TrackMetadataEnricher {

    @Autowired
    constructor(properties: SpotifyProperties, tokens: SpotifyAccessTokens, restClientBuilder: RestClient.Builder) :
        this(properties, tokens, restClientBuilder, DEFAULT_DEADLINE)

    private val restClient: RestClient = restClientBuilder.baseUrl(properties.apiUrl).build()

    override val app = MusicApp.SPOTIFY

    override fun enrich(tracks: List<Track>): List<Track> {
        if (tracks.isEmpty()) return tracks

        val permits = Semaphore(MAX_CONCURRENCY)
        val executor = Executors.newVirtualThreadPerTaskExecutor()
        return try {
            val tasks = tracks.map { track ->
                Callable {
                    permits.acquire()
                    try {
                        enrichOne(track)
                    } finally {
                        permits.release()
                    }
                }
            }
            // 전체 상한이 지나면 끝나지 않은 작업은 취소된다 (WTR-011)
            val futures = executor.invokeAll(tasks, deadline.toMillis(), TimeUnit.MILLISECONDS)
            val results = tracks.mapIndexed { index, original -> resultOrOriginal(futures[index], original) }
            val timedOut = futures.count { it.isCancelled }
            if (timedOut > 0) log.warn("Spotify 보강 시간 상한 초과: {}곡 원본 유지", timedOut)
            results
        } catch (e: InterruptedException) {
            Thread.currentThread().interrupt()
            tracks
        } finally {
            executor.shutdownNow()
        }
    }

    private fun resultOrOriginal(future: Future<Track>, original: Track): Track {
        if (future.isCancelled) return original
        return try {
            future.get()
        } catch (e: ExecutionException) {
            original
        }
    }

    /**
     * 실패하면 예외 대신 원본을 돌려준다 (포트의 약속).
     * 결과가 0건이면 제목 꼬리를 떼고 1회 다시 찾는다. 첫 결과를 채택하고 가수명은 비교하지 않는다 (WTR-011 2-2).
     */
    private fun enrichOne(track: Track): Track {
        val item = try {
            search(track.title, track.artist) ?: track.title.withoutTail()?.let { search(it, track.artist) }
        } catch (e: SourceUnavailableException) {
            return track
        } catch (e: RestClientException) {
            log.debug("Spotify 검색 실패: {}", e.javaClass.simpleName)
            return track
        } ?: return track

        val album = item.album
        val images = album?.images.orEmpty().mapNotNull { it.url?.takeIf(String::isNotBlank) }
        return track.copy(
            imageUrl = images.firstOrNull() ?: track.imageUrl,
            thumbnailUrl = images.lastOrNull() ?: track.thumbnailUrl,
            albumTitle = album?.name ?: track.albumTitle,
            albumType = album?.albumType ?: track.albumType,
            releaseDate = album?.releaseDate ?: track.releaseDate,
            link = item.externalUrls?.spotify?.takeIf(String::isNotBlank)?.let { TrackLink(app, it, TrackLink.Kind.TRACK) }
                ?: track.link,
        )
    }

    private fun search(title: String, artist: String): SpotifySearchResponse.TrackItem? {
        val query = "track:\"${title.withoutQuotes()}\" artist:\"${artist.withoutQuotes()}\""
        val token = tokens.token()
        return try {
            requestSearch(query, token)
        } catch (e: RestClientResponseException) {
            if (e.statusCode.value() != UNAUTHORIZED) throw failure("HTTP ${e.statusCode.value()}")
            // 토큰이 예상보다 일찍 만료됨: 그 토큰만 버리고 1회 재발급 후 1회 재시도한다 (COM-007)
            tokens.invalidate(token)
            try {
                requestSearch(query, tokens.token())
            } catch (retry: RestClientResponseException) {
                throw failure("재시도 후 HTTP ${retry.statusCode.value()}")
            }
        }
    }

    // 검색어는 템플릿 변수로 넣는다. 제목의 &, + 같은 문자도 인코딩되어 다른 파라미터로 오인되지 않는다
    private fun requestSearch(query: String, token: String): SpotifySearchResponse.TrackItem? =
        restClient.get()
            .uri("$SEARCH_PATH?q={q}&type=track&limit=1", query)
            .headers { it.setBearerAuth(token) }
            .retrieve()
            .body(SpotifySearchResponse::class.java)
            ?.tracks?.items?.firstOrNull()

    /** 끝의 괄호 묶음과 ` - 부제`를 모두 뗀 제목. 바뀌지 않았거나 비면 null (재검색하지 않음) */
    private fun String.withoutTail(): String? {
        var current = trim()
        while (true) {
            val next = current.replace(TAIL, "").trim()
            if (next == current) break
            current = next
        }
        return current.takeIf { it.isNotEmpty() && it != trim() }
    }

    private fun String.withoutQuotes(): String = replace("\"", "")

    private fun failure(reason: String): SourceUnavailableException {
        log.debug("Spotify 검색 실패: {}", reason)
        return SourceUnavailableException(SourceKind.METADATA, SOURCE, reason)
    }

    private companion object {
        const val SOURCE = "spotify"
        const val SEARCH_PATH = "/v1/search"
        const val MAX_CONCURRENCY = 8
        const val UNAUTHORIZED = 401
        val DEFAULT_DEADLINE: Duration = Duration.ofSeconds(3)

        // 제목 끝의 (…)·[…] 하나 또는 ` - 부제` (Remastered, feat., Live Version 등)
        val TAIL = Regex("""(\s*[(\[][^()\[\]]*[)\]]|\s+-\s+[^-]*)$""")
        val log = LoggerFactory.getLogger(SpotifyMetadataEnricher::class.java)
    }
}
