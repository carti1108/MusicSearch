package com.musicsearch.back.infrastructure.apple

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.catalog.SourcedTrack
import com.musicsearch.back.domain.catalog.TrackSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.TrackKey
import org.slf4j.LoggerFactory
import org.springframework.web.client.RestClient
import java.time.Duration

/**
 * 시드 아티스트 목록으로 차트 밖 곡을 채우는 iTunes Search 수집원 (REC-001 3절).
 *
 * 결과 중 아티스트가 시드와 같은 곡(정규화 키 기준, feat 표기 무시)만 쓴다. 아티스트 하나의 실패는 건너뛰고,
 * 모든 아티스트가 실패하면 소스 실패다.
 * iTunes Search 호출 제한(분당 약 20회) 때문에 호출 사이에 [minInterval]을 둔다. 한 번 수집은 아티스트 수 × 간격만큼 걸린다.
 */
class ITunesArtistTrackSource(
    restClientBuilder: RestClient.Builder,
    baseUrl: String,
    private val country: String,
    private val artists: List<String>,
    private val perArtist: Int,
    private val minInterval: Duration,
    private val sleeper: (Duration) -> Unit = { Thread.sleep(it.toMillis()) },
) : TrackSource {
    override val name = "itunes-search"

    private val restClient = restClientBuilder.baseUrl(baseUrl).build()
    private val mapper = jacksonObjectMapper()

    override fun fetch(): List<SourcedTrack> {
        val results = artists.mapIndexed { index, artist ->
            if (index > 0 && !minInterval.isZero) sleeper(minInterval)
            search(artist)
        }
        if (artists.isNotEmpty() && results.all { it == null }) {
            throw SourceUnavailableException(SourceKind.TRACKS, name, "모든 아티스트 검색 실패")
        }
        return results.filterNotNull().flatten()
    }

    private fun search(artist: String): List<SourcedTrack>? = try {
        // Content-Type이 text/javascript라 문자열로 받아 직접 파싱한다
        val body = restClient.get()
            .uri { uri ->
                // 이름은 URI 변수로 넘겨 +, &, {} 같은 문자도 값 안에서 인코딩되게 한다
                uri.path("/search")
                    .queryParam("term", "{term}")
                    .queryParam("entity", "song")
                    .queryParam("limit", perArtist)
                    .queryParam("country", country)
                    .build(artist)
            }
            .retrieve()
            .body(String::class.java)
            .orEmpty()
        val seedKey = TrackKey.ofArtist(artist)
        mapper.readValue(body, ITunesSearchResponse::class.java).results
            .filter { it.kind == SONG && it.trackName != null && it.artistName != null }
            .filter { TrackKey.ofArtist(it.artistName!!) == seedKey }
            .map {
                SourcedTrack(
                    title = it.trackName!!,
                    artist = it.artistName!!,
                    isrc = null,
                    releaseDate = it.releaseDate?.take(DATE_LENGTH),
                    sourceGenres = setOfNotNull(it.primaryGenreName?.takeIf(String::isNotBlank)),
                    chart = null,
                )
            }
    } catch (e: Exception) {
        log.warn("iTunes 검색 실패: artist={}, {}", artist, e.javaClass.simpleName)
        null
    }

    private companion object {
        const val SONG = "song"
        const val DATE_LENGTH = 10 // "2013-04-19T12:00:00Z" -> "2013-04-19"
        val log = LoggerFactory.getLogger(ITunesArtistTrackSource::class.java)
    }
}
