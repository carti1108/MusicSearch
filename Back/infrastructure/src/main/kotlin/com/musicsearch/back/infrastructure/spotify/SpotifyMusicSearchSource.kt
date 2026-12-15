package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.search.AlbumTrack
import com.musicsearch.back.domain.search.MusicSearchSource
import com.musicsearch.back.domain.search.SearchedAlbum
import com.musicsearch.back.domain.search.SearchedTrack
import com.musicsearch.back.infrastructure.config.SpotifyProperties
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException
import java.util.concurrent.Callable
import java.util.concurrent.ExecutionException
import java.util.concurrent.Executors

/**
 * Spotify 곡·앨범 검색 어댑터 (ARC-010, ADR-0025). 개인용 등급이라 공개 배포 전까지만 쓴다(#98).
 *
 * 검색은 한 번에 최대 10건이라(2026-02 변경) 필요한 페이지를 동시에 받아 순서대로 합친다.
 * 토큰이 일찍 만료되면 1회 재발급 후 1회 다시 부른다 (COM-007).
 */
@Component
class SpotifyMusicSearchSource(
    properties: SpotifyProperties,
    private val tokens: SpotifyAccessTokens,
    restClientBuilder: RestClient.Builder,
) : MusicSearchSource {

    private val restClient: RestClient = restClientBuilder.clone().baseUrl(properties.apiUrl).build()

    override fun searchTracks(query: String, market: String?, limit: Int): List<SearchedTrack> =
        pages(limit) { offset, size -> search(query, "track", market, offset, size).tracks?.items.orEmpty() }
            .mapNotNull { it.toSearchedTrack() }
            .distinctBy { it.id }
            .take(limit)

    override fun searchAlbums(query: String, market: String?, limit: Int): List<SearchedAlbum> =
        pages(limit) { offset, size -> search(query, "album", market, offset, size).albums?.items.orEmpty() }
            .mapNotNull { it.toSearchedAlbum() }
            .distinctBy { it.id }
            .take(limit)

    override fun albumTracks(albumId: String, market: String?): List<AlbumTrack> {
        val uri = "$ALBUMS_PATH/{id}/tracks?limit=$ALBUM_TRACK_LIMIT" + (if (market != null) "&market={market}" else "")
        val variables = listOfNotNull(albumId, market).toTypedArray()
        return authorized { token ->
            restClient.get().uri(uri, *variables).headers { it.setBearerAuth(token) }.retrieve()
                .body(SpotifyAlbumTracksResponse::class.java)
        }?.items.orEmpty().mapNotNull { track ->
            val id = track.id?.takeIf(String::isNotBlank) ?: return@mapNotNull null
            val title = track.name?.takeIf(String::isNotBlank) ?: return@mapNotNull null
            AlbumTrack(id, title, track.artists.names())
        }
    }

    /**
     * 페이지마다 가상 스레드 하나. 첫 페이지가 실패하면 전체를 실패로 보고,
     * 뒤 페이지 실패는 이미 받은 앞 페이지까지만 돌려준다(Spotify 일시 503 대비).
     */
    private fun <T> pages(limit: Int, fetch: (offset: Int, size: Int) -> List<T>): List<T> {
        val offsets = (0 until limit step PAGE_SIZE).toList()
        if (offsets.size == 1) return fetch(0, minOf(limit, PAGE_SIZE))
        val executor = Executors.newVirtualThreadPerTaskExecutor()
        return try {
            val futures = executor.invokeAll(offsets.map { offset -> Callable { fetch(offset, minOf(PAGE_SIZE, limit - offset)) } })
            val results = mutableListOf<T>()
            for ((index, future) in futures.withIndex()) {
                try {
                    results += future.get()
                } catch (e: ExecutionException) {
                    if (index == 0) throw e.cause as? SourceUnavailableException ?: failure("페이지 실패")
                    log.warn("Spotify 검색 {}번째 페이지를 건너뜀", index + 1)
                    break
                }
            }
            results
        } catch (e: InterruptedException) {
            Thread.currentThread().interrupt()
            throw failure("중단됨")
        } finally {
            executor.shutdownNow()
        }
    }

    // 검색어는 템플릿 변수로 넣어 &, + 같은 문자도 인코딩한다
    private fun search(query: String, type: String, market: String?, offset: Int, size: Int): SpotifyCatalogSearchResponse {
        val uri = "$SEARCH_PATH?q={q}&type=$type&limit=$size&offset=$offset" + (if (market != null) "&market={market}" else "")
        val variables = listOfNotNull(query, market).toTypedArray()
        return authorized { token ->
            restClient.get().uri(uri, *variables).headers { it.setBearerAuth(token) }.retrieve()
                .body(SpotifyCatalogSearchResponse::class.java)
        } ?: SpotifyCatalogSearchResponse()
    }

    private fun <T> authorized(call: (String) -> T): T {
        val token = tokens.token()
        return try {
            call(token)
        } catch (e: RestClientResponseException) {
            if (e.statusCode.value() != UNAUTHORIZED) throw failure("HTTP ${e.statusCode.value()}")
            tokens.invalidate(token)
            try {
                call(tokens.token())
            } catch (retry: RestClientResponseException) {
                throw failure("재시도 후 HTTP ${retry.statusCode.value()}")
            } catch (retry: RestClientException) {
                throw failure(retry.javaClass.simpleName)
            }
        } catch (e: RestClientException) {
            throw failure(e.javaClass.simpleName)
        }
    }

    private fun SpotifyCatalogSearchResponse.Track.toSearchedTrack(): SearchedTrack? {
        val id = id?.takeIf(String::isNotBlank) ?: return null
        val title = name?.takeIf(String::isNotBlank) ?: return null
        return SearchedTrack(
            id = id,
            title = title,
            artist = artists.names(),
            albumId = album?.id,
            albumTitle = album?.name,
            artworkUrl = album?.images?.firstUrl(),
            releaseDate = album?.releaseDate,
        )
    }

    private fun SpotifyCatalogSearchResponse.Album.toSearchedAlbum(): SearchedAlbum? {
        val id = id?.takeIf(String::isNotBlank) ?: return null
        val title = name?.takeIf(String::isNotBlank) ?: return null
        return SearchedAlbum(id, title, artists.names(), images.firstUrl(), releaseDate, totalTracks, albumType)
    }

    private fun List<SpotifyCatalogSearchResponse.Artist>.names(): String =
        mapNotNull { it.name?.takeIf(String::isNotBlank) }.joinToString(", ")

    private fun List<SpotifyCatalogSearchResponse.Image>.firstUrl(): String? =
        firstNotNullOfOrNull { it.url?.takeIf(String::isNotBlank) }

    private fun failure(reason: String): SourceUnavailableException {
        log.warn("Spotify 검색 실패: {}", reason)
        return SourceUnavailableException(SourceKind.SEARCH, SOURCE, reason)
    }

    private companion object {
        const val SOURCE = "spotify-search"
        const val SEARCH_PATH = "/v1/search"
        const val ALBUMS_PATH = "/v1/albums"
        const val PAGE_SIZE = 10
        const val ALBUM_TRACK_LIMIT = 50
        const val UNAUTHORIZED = 401
        val log = LoggerFactory.getLogger(SpotifyMusicSearchSource::class.java)
    }
}
