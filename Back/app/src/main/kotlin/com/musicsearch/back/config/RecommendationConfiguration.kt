package com.musicsearch.back.config

import com.fasterxml.jackson.databind.ObjectMapper
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.CatalogSnapshotReloader
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.catalog.TrackCatalog
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import com.musicsearch.back.domain.recommendation.CatalogSimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogWeatherRecommender
import com.musicsearch.back.domain.recommendation.CosineGenreSimilarity
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreMap
import com.musicsearch.back.domain.recommendation.GenreMapCalculator
import com.musicsearch.back.domain.recommendation.GenreMoodTable
import com.musicsearch.back.domain.recommendation.GetGenreMapUseCase
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.NoveltyDecayScoring
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.ScoringPolicy
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import com.musicsearch.back.domain.recommendation.WeatherMoodMapper
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.infrastructure.apple.AppleChartTrackSource
import com.musicsearch.back.infrastructure.apple.ITunesArtistTrackSource
import com.musicsearch.back.infrastructure.apple.ITunesGenreSource
import com.musicsearch.back.infrastructure.catalog.SqliteTrackCatalog
import com.musicsearch.back.infrastructure.config.RecommendationProperties
import com.musicsearch.back.infrastructure.table.FileGenreMoodTable
import com.musicsearch.back.infrastructure.table.FileGenreOverrides
import com.musicsearch.back.infrastructure.table.FileGenreTaxonomy
import com.musicsearch.back.infrastructure.table.GenreMoodTableFile
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.RuleWeatherMoodMapper
import com.musicsearch.back.infrastructure.table.SeedArtistsTable
import com.musicsearch.back.infrastructure.table.TableFiles
import com.musicsearch.back.infrastructure.table.TrackGenresTable
import com.musicsearch.back.infrastructure.table.WeatherMoodTable
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.web.client.RestClient
import java.time.Clock
import kotlin.random.Random

/**
 * 자체 추천 엔진 조립 (REC-001, ADR-0010, ADR-0012). 도메인은 Spring을 모르므로 여기서 직접 만든다.
 *
 * 어떤 저장소·표·외부 API를 쓸지는 이 파일과 [RecommendationProperties]만 안다.
 * 날씨 추천 포트는 이 엔진이 기본이다(`curation.recommender`가 없거나 `catalog`).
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
        moodWeightInSimilarity = properties.moodWeightInSimilarity,
        relationWeightInSimilarity = properties.relationWeightInSimilarity,
    )

    @Bean
    fun trackCatalog(): TrackCatalog = SqliteTrackCatalog(properties.catalogPath)

    // --- 표 파일 (형식이 틀리면 기동 실패) ---

    @Bean
    fun genreTaxonomyTable(): GenreTaxonomyTable = read(properties.tables.taxonomy, GenreTaxonomyTable::class.java)

    @Bean
    fun genreMoodTableFile(): GenreMoodTableFile = read(properties.tables.mood, GenreMoodTableFile::class.java)

    @Bean
    fun genreTaxonomy(table: GenreTaxonomyTable): GenreTaxonomy = FileGenreTaxonomy(table)

    @Bean
    fun genreMoodTable(file: GenreMoodTableFile, taxonomy: GenreTaxonomyTable): GenreMoodTable =
        FileGenreMoodTable(file, taxonomy.categories.toSet())

    @Bean
    fun weatherMoodMapper(moods: GenreMoodTableFile): WeatherMoodMapper =
        RuleWeatherMoodMapper(read(properties.tables.weather, WeatherMoodTable::class.java), moods.moods.toSet())

    // --- 엔진 ---

    @Bean
    fun trackVectorizer(taxonomy: GenreTaxonomy, moodTable: GenreMoodTable, settings: RecommendationSettings) =
        TrackVectorizer(taxonomy, moodTable, settings)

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

    /** 가수 사전. 장르·결이 표에 없거나 related가 사전 밖이면 기동 실패 (REC-001 3절) */
    @Bean
    fun artistProfileRegistry(seedArtists: SeedArtistsTable, taxonomy: GenreTaxonomyTable, mood: GenreMoodTableFile) =
        seedArtists.toRegistry(taxonomy, mood)

    // --- 2D 장르 맵 (REC-001-B, MAP-001) ---

    /** 계보가 사전 밖을 가리키면 기동 실패 */
    @Bean
    fun genreGraph(taxonomy: GenreTaxonomyTable): GenreGraph = taxonomy.toGenreGraph()

    /** 기동 때 한 번 계산한다. 활성 세부장르가 없어도 기동은 성공하고 API가 TRACKS_UNAVAILABLE로 실패한다 */
    @Bean
    fun genreMap(graph: GenreGraph, artists: ArtistProfileRegistry): GenreMap = GenreMapCalculator().calculate(graph, artists)

    @Bean
    fun getGenreMapUseCase(map: GenreMap) = GetGenreMapUseCase(map)

    @Bean
    fun scoringPolicy(settings: RecommendationSettings): ScoringPolicy = NoveltyDecayScoring(settings.lambda)

    // Random.Default는 스레드 안전하다
    @Bean
    fun trackSelector(settings: RecommendationSettings) = TrackSelector(settings, Random.Default)

    @Bean
    @ConditionalOnProperty(name = ["curation.recommender"], havingValue = "catalog", matchIfMissing = true)
    fun catalogWeatherRecommender(
        snapshots: CatalogSnapshotHolder,
        moodMapper: WeatherMoodMapper,
        scoring: ScoringPolicy,
        selector: TrackSelector,
        clock: Clock,
    ): TrackRecommender = CatalogWeatherRecommender(snapshots, moodMapper, scoring, selector, clock)

    /** 카탈로그 밖 시드는 iTunes로 곡 장르를 한 번 조회한다 (REC-001-F ④, 재시도 없음) */
    @Bean
    fun similarTrackRecommender(
        snapshots: CatalogSnapshotHolder,
        vectorizer: TrackVectorizer,
        restClientBuilder: RestClient.Builder,
        overrides: GenreOverrides,
        scoring: ScoringPolicy,
        selector: TrackSelector,
        settings: RecommendationSettings,
        artists: ArtistProfileRegistry,
    ): SimilarTrackRecommender {
        val apple = properties.apple
        return CatalogSimilarTrackRecommender(
            snapshots, vectorizer, ITunesGenreSource(restClientBuilder, apple.itunesBaseUrl, apple.itunesCountry), overrides,
            CosineGenreSimilarity, scoring, selector, settings, artists,
        )
    }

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
