package com.musicsearch.back.infrastructure.apple

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.TrackKey
import org.springframework.web.client.RestClient

/**
 * 카탈로그 밖 디깅 시드의 곡 장르를 iTunes Search로 한 번 조회한다 (REC-001-F ④, 재시도 없음).
 *
 * 곡명+아티스트로 검색해 정규화 키가 같은 곡의 `primaryGenreName`을 준다. 같은 곡이 없으면 빈 집합이다.
 */
class ITunesGenreSource(
    restClientBuilder: RestClient.Builder,
    baseUrl: String,
    private val country: String,
) : GenreSource {
    private val restClient = restClientBuilder.baseUrl(baseUrl).build()
    private val mapper = jacksonObjectMapper()

    override fun recordingGenres(isrc: String?, title: String, artist: String): Set<String> {
        val results = try {
            // Content-Type이 text/javascript라 문자열로 받아 직접 파싱한다
            val body = restClient.get()
                .uri { uri ->
                    uri.path("/search")
                        .queryParam("term", "{term}")
                        .queryParam("entity", "song")
                        .queryParam("limit", SEARCH_LIMIT)
                        .queryParam("country", country)
                        .build("$title $artist")
                }
                .retrieve()
                .body(String::class.java)
                .orEmpty()
            mapper.readValue(body, ITunesSearchResponse::class.java).results
        } catch (e: Exception) {
            throw SourceUnavailableException(SourceKind.TRACKS, NAME, e.toString())
        }
        val seedKey = TrackKey.of(title, artist)
        return results
            .firstOrNull { it.trackName != null && it.artistName != null && TrackKey.of(it.trackName, it.artistName) == seedKey }
            ?.primaryGenreName?.takeIf(String::isNotBlank)
            ?.let(::setOf)
            .orEmpty()
    }

    private companion object {
        const val NAME = "itunes-genre"
        const val SEARCH_LIMIT = 10
    }
}
