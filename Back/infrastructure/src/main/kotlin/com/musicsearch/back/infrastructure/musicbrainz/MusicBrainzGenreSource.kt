package com.musicsearch.back.infrastructure.musicbrainz

import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException
import org.springframework.web.util.UriBuilder
import java.net.URI
import java.util.Locale

/**
 * MusicBrainz 장르 소스 (REC-001 3절). 모든 요청에 User-Agent를 붙이고 [MusicBrainzRateLimiter]로 초당 1회를 지킨다.
 *
 * - 곡: ISRC가 있으면 ISRC → 녹음, 없으면 곡명+아티스트 검색 → 녹음. 녹음의 `inc=genres` (ISRC 조회는 genres를 못 붙여 2회 호출)
 * - 아티스트: 검색 → `inc=genres`
 * - 검색은 일치 점수 [MIN_SCORE] 이상만 쓴다(검색 1위가 엉뚱한 버전일 수 있어서)
 * - 장르는 투표 수가 붙어 오고 1표짜리 잡음이 많아, 최다 득표의 [MIN_VOTE_RATIO] 이상만 득표순 [MAX_GENRES]개까지 쓴다
 * - 404와 결과 0건은 빈 집합. 503은 간격을 두고 2회 재시도한 뒤 실패
 */
class MusicBrainzGenreSource(
    restClientBuilder: RestClient.Builder,
    baseUrl: String,
    userAgent: String,
    private val limiter: MusicBrainzRateLimiter,
) : GenreSource {

    private val restClient = restClientBuilder.baseUrl(baseUrl).defaultHeader("User-Agent", userAgent).build()

    override fun recordingGenres(isrc: String?, title: String, artist: String): Set<String> {
        val recordingId = isrc?.let(::recordingByIsrc) ?: searchRecording(title, artist) ?: return emptySet()
        return genresOf("recording", recordingId)
    }

    override fun artistGenres(artist: String): Set<String> {
        val query = "artist:\"${escape(artist)}\""
        val artistId = search("artist", query)?.artists?.bestMatch() ?: return emptySet()
        return genresOf("artist", artistId)
    }

    /**
     * MusicBrainz WS/2는 장르 간 "subgenre of" 관계를 주지 않는다(2026-10-26 확인: `/ws/2/genre/{id}?inc=genre-rels`가
     * 이름만 돌려줌, 관계는 웹페이지 HTML에만 있음). 그래서 빈 집합을 돌려주고, 대분류에 닿지 않는 장르는
     * `genre-taxonomy.json`의 수동 매핑으로 처리한다.
     */
    override fun parentGenres(genre: String): Set<String> = emptySet()

    private fun recordingByIsrc(isrc: String): String? =
        get(MusicBrainzSearch::class.java) { it.path("/ws/2/isrc/{isrc}").queryParam("fmt", "json").build(isrc) }
            ?.recordings?.bestMatch()

    private fun searchRecording(title: String, artist: String): String? {
        val query = "recording:\"${escape(title)}\" AND artist:\"${escape(artist)}\""
        return search("recording", query)?.recordings?.bestMatch()
    }

    // 검색어는 URI 변수로 넘겨 &, ", \ 같은 문자도 값 안에서 인코딩되게 한다
    private fun search(entity: String, query: String): MusicBrainzSearch? = get(MusicBrainzSearch::class.java) {
        it.path("/ws/2/{entity}").queryParam("query", "{query}").queryParam("limit", 1).queryParam("fmt", "json")
            .build(entity, query)
    }

    private fun genresOf(entity: String, id: String): Set<String> {
        val genres = get(MusicBrainzGenres::class.java) {
            it.path("/ws/2/{entity}/{id}").queryParam("inc", "genres").queryParam("fmt", "json").build(entity, id)
        }?.genres.orEmpty().filter { it.name.isNotBlank() }
        val maxCount = genres.maxOfOrNull { it.count } ?: return emptySet()
        return genres.filter { it.count >= maxCount * MIN_VOTE_RATIO }
            .sortedByDescending { it.count }
            .take(MAX_GENRES)
            .map { it.name.trim().lowercase(Locale.ROOT) }
            .toSet()
    }

    private fun List<MusicBrainzSearch.Hit>.bestMatch(): String? =
        firstOrNull { it.score >= MIN_SCORE && it.id.isNotBlank() }?.id

    /** 404면 null. 503은 [MAX_RETRIES]회 재시도 */
    private fun <T> get(type: Class<T>, uri: (UriBuilder) -> URI): T? {
        repeat(MAX_RETRIES + 1) { attempt ->
            try {
                return limiter.call { restClient.get().uri(uri).retrieve().body(type) }
            } catch (e: RestClientResponseException) {
                when (e.statusCode.value()) {
                    HttpStatus.NOT_FOUND.value() -> return null
                    HttpStatus.SERVICE_UNAVAILABLE.value() -> log.debug("MusicBrainz 503, 재시도 {}", attempt + 1)
                    else -> throw failure("HTTP ${e.statusCode.value()}")
                }
            } catch (e: RestClientException) {
                // MusicBrainz URL에는 키가 없어 원인 메시지를 남겨도 된다 (COM-005)
                throw failure(e.mostSpecificCause.toString())
            }
        }
        throw failure("HTTP 503")
    }

    private fun failure(reason: String): SourceUnavailableException {
        log.warn("MusicBrainz 호출 실패: {}", reason)
        return SourceUnavailableException(SourceKind.TRACKS, SOURCE, reason)
    }

    // Lucene 구문의 따옴표 안에서는 \ 와 " 만 이스케이프하면 된다
    private fun escape(value: String) = value.replace("\\", "\\\\").replace("\"", "\\\"")

    private companion object {
        const val SOURCE = "musicbrainz"
        const val MIN_SCORE = 90
        const val MIN_VOTE_RATIO = 0.2
        const val MAX_GENRES = 5
        const val MAX_RETRIES = 2
        val log = LoggerFactory.getLogger(MusicBrainzGenreSource::class.java)
    }
}
