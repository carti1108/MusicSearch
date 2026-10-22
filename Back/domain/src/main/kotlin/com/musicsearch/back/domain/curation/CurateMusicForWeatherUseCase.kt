package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.WeatherRepository
import java.time.Duration

/**
 * 위경도로 날씨 기반 추천을 만든다 (WTR-005, WTR-006).
 *
 * 좌표 검증·격자화 -> 캐시 Hit면 반환 -> 날씨 -> 추천 20곡 -> 보강 -> 저장 -> 반환.
 * 포트(인터페이스)에만 의존하며, 어떤 외부 API나 캐시를 쓰는지는 모른다 (ADR-0002).
 * Spring을 모르는 모듈이라 어노테이션 없이 두고, app 모듈에서 조립한다.
 */
class CurateMusicForWeatherUseCase(
    private val weatherRepository: WeatherRepository,
    private val trackRecommender: TrackRecommender,
    private val metadataEnricher: TrackMetadataEnricher,
    private val cache: CurationCache,
) {

    /**
     * @throws InvalidCoordinateException 위경도가 범위 밖이거나 숫자가 아닐 때 (캐시를 거치지 않음)
     * @throws SourceUnavailableException 날씨나 곡을 가져올 수 없을 때 (결과를 캐시하지 않음)
     */
    fun execute(latitude: Double, longitude: Double): WeatherCuration {
        val coordinate = GridCoordinate.of(latitude, longitude)
        cache.get(coordinate)?.let { return it }

        // 외부 API에도 격자 좌표를 쓴다 (WTR-006)
        val weather = weatherRepository.fetchCurrentWeather(coordinate.latitudeValue, coordinate.longitudeValue)
        val recommended = trackRecommender.recommend(weather, TRACK_LIMIT)
        val enriched = metadataEnricher.enrich(recommended)

        // 여기까지 오면 성공이다. 실패는 위에서 예외로 끝나므로 저장되지 않는다
        val curation = WeatherCuration(weather, enriched)
        cache.put(coordinate, curation, ttlFor(recommended, enriched))
        return curation
    }

    // 보강 결과가 원본과 달라진 곡이 하나도 없으면 보강이 전부 실패한 것으로 본다 (WTR-006, WTR-011)
    private fun ttlFor(recommended: List<Track>, enriched: List<Track>): Duration {
        val enrichedCount = recommended.zip(enriched).count { (original, result) -> original != result }
        return if (enrichedCount == 0) DEGRADED_TTL else DEFAULT_TTL
    }

    companion object {
        const val TRACK_LIMIT = 20
        val DEFAULT_TTL: Duration = Duration.ofMinutes(30)
        val DEGRADED_TTL: Duration = Duration.ofMinutes(5)
    }
}
