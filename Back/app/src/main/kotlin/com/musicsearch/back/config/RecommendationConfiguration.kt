package com.musicsearch.back.config

import com.fasterxml.jackson.databind.ObjectMapper
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.catalog.CatalogSnapshotReloader
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.catalog.TrackCatalog
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.CatalogSimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CosineGenreSimilarity
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GenreLayout
import com.musicsearch.back.domain.recommendation.GenreMapCalculator
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.NoveltyDecayScoring
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.ScoringPolicy
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.SuggestTrackGenresUseCase
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import com.musicsearch.back.infrastructure.apple.AppleChartTrackSource
import com.musicsearch.back.infrastructure.apple.ITunesArtistTrackSource
import com.musicsearch.back.infrastructure.apple.ITunesGenreSource
import com.musicsearch.back.infrastructure.catalog.SqliteTrackCatalog
import com.musicsearch.back.infrastructure.config.RecommendationProperties
import com.musicsearch.back.infrastructure.table.FileGenreOverrides
import com.musicsearch.back.infrastructure.table.FileGenreTaxonomy
import com.musicsearch.back.infrastructure.table.GenreLayoutTable
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.SeedArtistsTable
import com.musicsearch.back.infrastructure.table.TableFiles
import com.musicsearch.back.infrastructure.table.TrackGenresTable
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.web.client.RestClient
import java.time.Clock
import kotlin.random.Random

/**
 * 자체 추천 엔진 조립 (REC-001, ADR-0010, ADR-0012). 도메인은 Spring을 모르므로 여기서 직접 만든다.
 *
 * 어떤 저장소·표·외부 API를 쓸지는 이 파일과 [RecommendationProperties]만 안다.
 */
@Configuration
class RecommendationConfiguration(
    private val properties: RecommendationProperties,
    private val objectMapper: ObjectMapper,
) {

    @Bean
    fun recommendationClock(): Clock = Clock.systemDefaultZone()

    @Bean
    fun recommendationSettings() = RecommendationSettings(
        lambda = properties.lambda,
        candidatePoolSize = properties.candidatePoolSize,
        maxPerArtistInPool = properties.maxPerArtistInPool,
        maxPerArtist = properties.maxPerArtist,
        randomize = properties.randomize,
        subgenreWeight = properties.subgenreWeight,
        categoryWeight = properties.categoryWeight,
        relationWeightInSimilarity = properties.relationWeightInSimilarity,
    )

    @Bean
    fun trackCatalog(): TrackCatalog = SqliteTrackCatalog(properties.catalogPath)

    // --- 표 파일 (형식이 틀리면 기동 실패) ---

    @Bean
    fun genreTaxonomyTable(): GenreTaxonomyTable = read(properties.tables.taxonomy, GenreTaxonomyTable::class.java)

    @Bean
    fun genreTaxonomy(table: GenreTaxonomyTable): GenreTaxonomy = FileGenreTaxonomy(table)

    // --- 엔진 ---

    @Bean
    fun trackVectorizer(taxonomy: GenreTaxonomy, settings: RecommendationSettings) = TrackVectorizer(taxonomy, settings)

    @Bean
    fun genreOverrides(): GenreOverrides = FileGenreOverrides(read(properties.tables.trackGenres, TrackGenresTable::class.java))

    /**
     * 첫 스냅샷은 저장된 카탈로그에 직접 지정 장르를 덮어써 만든다.
     * 비어 있어도 기동은 성공하고, 추천은 TRACKS_UNAVAILABLE로 실패한다.
     */
    @Bean
    fun catalogSnapshotHolder(catalog: TrackCatalog, vectorizer: TrackVectorizer, overrides: GenreOverrides) =
        CatalogSnapshotHolder(CatalogSnapshotReloader.build(catalog, overrides, vectorizer))

    @Bean
    fun catalogSnapshotReloader(
        catalog: TrackCatalog,
        overrides: GenreOverrides,
        vectorizer: TrackVectorizer,
        snapshots: CatalogSnapshotHolder,
    ) = CatalogSnapshotReloader(catalog, overrides, vectorizer, snapshots)

    @Bean
    fun seedArtistsTable(): SeedArtistsTable = read(properties.tables.seedArtists, SeedArtistsTable::class.java)

    /** 가수 사전. 장르가 표에 없거나 related가 사전 밖이면 기동 실패 (REC-001 3절) */
    @Bean
    fun artistProfileRegistry(seedArtists: SeedArtistsTable, taxonomy: GenreTaxonomyTable) = seedArtists.toRegistry(taxonomy)

    // --- 2D 장르 맵 (REC-001-B, MAP-001) ---

    /** 계보가 사전 밖을 가리키면 기동 실패 */
    @Bean
    fun genreGraph(taxonomy: GenreTaxonomyTable): GenreGraph = taxonomy.toGenreGraph()

    /** 장르 사전 생성 때 계산해 둔 좌표 (ADR-0023). 형식이 틀리거나 장르 사전·가수 사전이 그 뒤 바뀌었으면 기동 실패 */
    @Bean
    fun genreLayout(): GenreLayout {
        val inputHash = GenreLayoutTable.inputHash(
            TableFiles.readBytes(properties.tables.taxonomy),
            TableFiles.readBytes(properties.tables.seedArtists),
        )
        return read(properties.tables.layout, GenreLayoutTable::class.java).toGenreLayout(inputHash)
    }

    /** 기동 때 한 번 인접 장르를 계산한다. 좌표의 장르 목록이 사전과 다르면 기동 실패 */
    @Bean
    fun genreMap(graph: GenreGraph, artists: ArtistProfileRegistry, layout: GenreLayout): GenreMap =
        GenreMapCalculator().calculate(graph, artists, layout)

    @Bean
    fun getGenreMapUseCase(map: GenreMap) = GetGenreMapUseCase(map)

    @Bean
    fun scoringPolicy(settings: RecommendationSettings): ScoringPolicy = NoveltyDecayScoring(settings.lambda)

    // Random.Default는 스레드 안전하다
    @Bean
    fun trackSelector(settings: RecommendationSettings) = TrackSelector(settings, Random.Default)

    /** 카탈로그 밖 곡의 장르를 iTunes로 한 번 조회한다 (REC-001-E·G ④, 재시도 없음) */
    @Bean
    fun genreSource(restClientBuilder: RestClient.Builder): GenreSource {
        val apple = properties.apple
        return ITunesGenreSource(restClientBuilder, apple.itunesBaseUrl, apple.itunesCountry)
    }

    @Bean
    fun similarTrackRecommender(
        snapshots: CatalogSnapshotHolder,
        vectorizer: TrackVectorizer,
        genreSource: GenreSource,
        overrides: GenreOverrides,
        scoring: ScoringPolicy,
        selector: TrackSelector,
        settings: RecommendationSettings,
        artists: ArtistProfileRegistry,
    ): SimilarTrackRecommender = CatalogSimilarTrackRecommender(
        snapshots, vectorizer, genreSource, overrides, CosineGenreSimilarity, scoring, selector, settings, artists,
    )

    /** 아카이브 기록 때 세부장르 제안 (REC-001-E) */
    @Bean
    fun suggestTrackGenresUseCase(
        graph: GenreGraph,
        snapshots: CatalogSnapshotHolder,
        overrides: GenreOverrides,
        artists: ArtistProfileRegistry,
        genreSource: GenreSource,
    ) = SuggestTrackGenresUseCase(graph, snapshots, overrides, artists, genreSource)

    // --- 수집 ---

    @Bean
    fun appleChartTrackSource(restClientBuilder: RestClient.Builder): AppleChartTrackSource {
        val apple = properties.apple
        return AppleChartTrackSource(restClientBuilder, apple.rssBaseUrl, apple.chartCountries, apple.chartSize)
    }

    @Bean
    fun itunesArtistTrackSource(restClientBuilder: RestClient.Builder, artists: ArtistProfileRegistry): ITunesArtistTrackSource {
        val apple = properties.apple
        return ITunesArtistTrackSource(restClientBuilder, apple.itunesBaseUrl, artists.profiles, apple.perArtist, apple.minInterval)
    }

    @Bean
    fun refreshCatalogUseCase(
        chart: AppleChartTrackSource,
        itunes: ITunesArtistTrackSource,
        catalog: TrackCatalog,
        reloader: CatalogSnapshotReloader,
        clock: Clock,
    ) = RefreshCatalogUseCase(
        listOf(chart, itunes), catalog, reloader, clock, properties.apple.rankPopularityTop, properties.apple.rankPopularityBottom,
    )

    private fun <T> read(location: String, type: Class<T>): T = TableFiles.read(location, type, objectMapper)
}
