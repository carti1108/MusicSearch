package com.musicsearch.back.infrastructure.apple

import com.musicsearch.back.domain.catalog.ChartEntry
import com.musicsearch.back.domain.catalog.SourcedTrack
import com.musicsearch.back.domain.catalog.TrackSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import org.slf4j.LoggerFactory
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException

/**
 * Apple Music 국가별 인기곡 차트 RSS 수집원 (REC-001 3절). 순위는 인기도 계산에 쓴다.
 *
 * 국가 하나가 실패하면 그 국가만 건너뛰고, 모든 국가가 실패해야 소스 실패다. ISRC는 RSS에 없다.
 */
class AppleChartTrackSource(
    restClientBuilder: RestClient.Builder,
    baseUrl: String,
    private val countries: List<String>,
    private val size: Int,
) : TrackSource {
    override val name = "apple-chart"

    private val restClient = restClientBuilder.baseUrl(baseUrl).build()

    override fun fetch(): List<SourcedTrack> {
        val byCountry = countries.mapNotNull { country -> fetchCountry(country)?.let { country to it } }
        if (byCountry.isEmpty()) throw SourceUnavailableException(SourceKind.TRACKS, name, "모든 국가 차트 실패: $countries")
        return byCountry.flatMap { (country, songs) ->
            songs.mapIndexed { index, song ->
                SourcedTrack(
                    title = song.name,
                    artist = song.artistName,
                    isrc = null,
                    releaseDate = song.releaseDate,
                    // "Music"은 모든 곡에 붙는 최상위 장르라 뺀다
                    sourceGenres = song.genres.map { it.name }.filter { it.isNotBlank() && it != GENERIC_GENRE }.toSet(),
                    chart = ChartEntry(country, index + 1),
                )
            }
        }
    }

    private fun fetchCountry(country: String): List<AppleChartResponse.Song>? = try {
        restClient.get()
            .uri("/api/v2/{country}/music/most-played/{size}/songs.json", country, size)
            .retrieve()
            .body(AppleChartResponse::class.java)
            ?.feed?.results.orEmpty()
    } catch (e: RestClientException) {
        // RSS URL에는 키가 없어 원인 메시지를 남겨도 된다 (COM-005)
        log.warn("Apple 차트 수집 실패: country={}, {}", country, e.mostSpecificCause.toString())
        null
    }

    private companion object {
        const val GENERIC_GENRE = "Music"
        val log = LoggerFactory.getLogger(AppleChartTrackSource::class.java)
    }
}
