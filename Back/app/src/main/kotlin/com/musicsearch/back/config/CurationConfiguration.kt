package com.musicsearch.back.config

import com.musicsearch.back.domain.curation.CurateMusicForWeatherUseCase
import com.musicsearch.back.domain.curation.CurationCache
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.domain.curation.TrackEnrichment
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.WeatherRepository
import org.springframework.beans.factory.ObjectProvider
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

/**
 * 구현체 조립 (ADR-0002). iOS의 AppComponent에 해당한다.
 *
 * 도메인 UseCase는 Spring을 모르므로 어노테이션 대신 여기서 직접 만든다.
 * 각 포트에 어떤 어댑터가 들어올지는 Spring이 찾아 주입한다 (예: curation.recommender 설정값).
 */
@Configuration
class CurationConfiguration {

    /** 앱별 보강 어댑터를 모은다. 설정으로 꺼진 어댑터는 빈이 없어 그 앱은 이미지 없이 응답한다 (WTR-011, ADR-0013) */
    @Bean
    fun trackEnrichment(enrichers: ObjectProvider<TrackMetadataEnricher>): TrackEnrichment =
        TrackEnrichment(enrichers.orderedStream().toList())

    @Bean
    fun curateMusicForWeatherUseCase(
        weatherRepository: WeatherRepository,
        trackRecommender: TrackRecommender,
        enrichment: TrackEnrichment,
        cache: CurationCache,
    ): CurateMusicForWeatherUseCase =
        CurateMusicForWeatherUseCase(weatherRepository, trackRecommender, enrichment, cache)

    @Bean
    fun findSimilarTracksUseCase(
        recommender: SimilarTrackRecommender,
        enrichment: TrackEnrichment,
        cache: SimilarTracksCache,
    ): FindSimilarTracksUseCase = FindSimilarTracksUseCase(recommender, enrichment, cache)
}
