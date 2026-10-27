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

    /** 실패하면 예외 대신 원본을 돌려준다 (포트의 약속) */
    private fun enrichOne(track: Track): Track {
        val query = "track:\"${track.title.withoutQuotes()}\" artist:\"${track.artist.withoutQuotes()}\""
        val item = try {
            search(query)
        } catch (e: SourceUnavailableException) {
            return track
        } catch (e: RestClientException) {
            log.debug("Spotify 검색 실패: {}", e.javaClass.simpleName)
            return track
        } ?: return track

        if (!artistMatches(track.artist, item)) return track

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

    private fun search(query: String): SpotifySearchResponse.TrackItem? {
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

    /** 결과 곡의 가수 중 하나가 원본의 주 가수명과 같을 때만 같은 곡으로 본다 (WTR-011 매칭 검증) */
    private fun artistMatches(originalArtist: String, item: SpotifySearchResponse.TrackItem): Boolean {
        val expected = primaryArtist(originalArtist)
        if (expected.isEmpty()) return false
        return item.artists.any { it.name?.normalized() == expected }
    }

    // 추천 곡은 참여 가수를 가수명 한 줄에 붙이고("A feat. B") Spotify는 가수를 목록으로 따로 준다.
    // 그래서 feat. 이후를 제거한 주 가수명으로 비교한다. 별칭 차이(Musiq / Musiq Soulchild)는 오탐 방지를 위해 허용하지 않는다
    private fun primaryArtist(original: String): String = original.replace(FEATURING, "").normalized()

    private fun String.normalized(): String = trim().lowercase()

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

        // 앞뒤에 공백이 있는 feat., ft., featuring과 그 뒤를 모두 지운다 (대소문자 무시)
        val FEATURING = Regex("""\s+(feat\.?|ft\.?|featuring)\s+.*$""", RegexOption.IGNORE_CASE)
        val log = LoggerFactory.getLogger(SpotifyMetadataEnricher::class.java)
    }
}
