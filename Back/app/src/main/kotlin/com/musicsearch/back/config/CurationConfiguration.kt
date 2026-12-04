package com.musicsearch.back.config

import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.GenreCrateCache
import com.musicsearch.back.domain.curation.GetGenreCrateUseCase
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.domain.curation.TrackEnrichment
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import org.springframework.beans.factory.ObjectProvider
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

/**
 * 구현체 조립 (ADR-0002). iOS의 AppComponent에 해당한다.
 *
 * 도메인 UseCase는 Spring을 모르므로 어노테이션 대신 여기서 직접 만든다.
 * 각 포트에 어떤 어댑터가 들어올지는 Spring이 찾아 주입한다.
 */
@Configuration
class CurationConfiguration {

    /** 앱별 보강 어댑터를 모은다. 설정으로 꺼진 어댑터는 빈이 없어 그 앱은 이미지 없이 응답한다 (WTR-011, ADR-0013) */
    @Bean
    fun trackEnrichment(enrichers: ObjectProvider<TrackMetadataEnricher>): TrackEnrichment =
        TrackEnrichment(enrichers.orderedStream().toList())

    @Bean
    fun findSimilarTracksUseCase(
        recommender: SimilarTrackRecommender,
        enrichment: TrackEnrichment,
        cache: SimilarTracksCache,
    ): FindSimilarTracksUseCase = FindSimilarTracksUseCase(recommender, enrichment, cache)

    @Bean
    fun getGenreCrateUseCase(
        genres: GenreGraph,
        snapshots: CatalogSnapshotHolder,
        selector: TrackSelector,
        settings: RecommendationSettings,
        enrichment: TrackEnrichment,
        cache: GenreCrateCache,
    ): GetGenreCrateUseCase = GetGenreCrateUseCase(genres, snapshots, selector, settings, enrichment, cache)
}
