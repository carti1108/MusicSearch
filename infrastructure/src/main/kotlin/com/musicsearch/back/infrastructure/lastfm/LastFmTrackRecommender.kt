package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.infrastructure.config.LastFmProperties
import org.slf4j.LoggerFactory
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException

/**
 * Last.fm 어댑터: 도메인 포트 [TrackRecommender]의 구현체 (ADR-0002).
 * 날씨 → 무드 태그(WTR-004) → `tag.gettoptracks`(WTR-005) → 정제(WTR-010).
 *
 * `curation.recommender: lastfm`일 때 등록된다. 다른 추천 소스로 바꿀 때는 새 어댑터를 추가하고 이 값만 바꾼다.
 */
@Component
@ConditionalOnProperty(name = ["curation.recommender"], havingValue = "lastfm", matchIfMissing = true)
class LastFmTrackRecommender(
    private val properties: LastFmProperties,
    private val tagMapper: LastFmTagMapper,
    restClientBuilder: RestClient.Builder,
) : TrackRecommender {

    private val restClient: RestClient = restClientBuilder.baseUrl(properties.baseUrl).build()

    override fun recommend(weather: Weather, limit: Int): List<Track> {
        val tag = tagMapper.map(weather.condition)
        val response = try {
            restClient.get()
                .uri { uri ->
                    uri.path(API_PATH)
                        .queryParam("method", METHOD)
                        .queryParam("tag", tag)
                        .queryParam("limit", limit)
                        .queryParam("api_key", properties.apiKey)
                        .queryParam("format", "json")
                        .build()
                }
                .retrieve()
                .body(LastFmTopTracksResponse::class.java)
        } catch (e: RestClientResponseException) {
            throw failure("HTTP ${e.statusCode.value()}")
        } catch (e: RestClientException) {
            throw failure(e.javaClass.simpleName)
        }

        val body = response ?: throw failure("빈 응답")
        // HTTP 200이어도 본문이 에러일 수 있다 (COM-006)
        body.error?.let { code -> throw failure("Last.fm 에러 코드 $code") }
        val items = body.tracks?.track ?: throw failure("응답 형식 오류")

        val tracks = LastFmTrackNormalizer.normalize(items).take(limit)
        // 정제 후 0곡이면 실패로 취급한다. 예외로 끝나므로 캐시되지 않는다 (WTR-010)
        if (tracks.isEmpty()) throw failure("정제 후 0곡")

        log.debug("Last.fm 태그 '{}'로 {}곡 추천", tag, tracks.size)
        return tracks
    }

    // URL에 api_key가 포함되므로 원인 예외 메시지는 남기지 않는다 (COM-005)
    private fun failure(reason: String): SourceUnavailableException {
        log.warn("Last.fm 호출 실패: {}", reason)
        return SourceUnavailableException(SourceKind.TRACKS, SOURCE, reason)
    }

    private companion object {
        const val SOURCE = "lastfm"
        const val API_PATH = "/2.0/"
        const val METHOD = "tag.gettoptracks"
        val log = LoggerFactory.getLogger(LastFmTrackRecommender::class.java)
    }
}
