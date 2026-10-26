package com.musicsearch.back.config

import com.fasterxml.jackson.databind.ObjectMapper
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.domain.catalog.TrackCatalog
import com.musicsearch.back.domain.recommendation.CatalogSimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogWeatherRecommender
import com.musicsearch.back.domain.recommendation.CosineGenreSimilarity
import com.musicsearch.back.domain.recommendation.GenreMoodTable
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
import com.musicsearch.back.infrastructure.catalog.CachedGenreParents
import com.musicsearch.back.infrastructure.catalog.SqliteTrackCatalog
import com.musicsearch.back.infrastructure.config.RecommendationProperties
import com.musicsearch.back.infrastructure.musicbrainz.MusicBrainzGenreSource
import com.musicsearch.back.infrastructure.musicbrainz.MusicBrainzRateLimiter
import com.musicsearch.back.infrastructure.table.FileGenreMoodTable
import com.musicsearch.back.infrastructure.table.FileGenreTaxonomy
import com.musicsearch.back.infrastructure.table.GenreMoodTableFile
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.RuleWeatherMoodMapper
import com.musicsearch.back.infrastructure.table.SeedArtistsTable
import com.musicsearch.back.infrastructure.table.TableFiles
import com.musicsearch.back.infrastructure.table.WeatherMoodTable
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.boot.http.client.ClientHttpRequestFactoryBuilder
import org.springframework.boot.http.client.ClientHttpRequestFactorySettings
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.web.client.RestClient
import java.time.Clock
import kotlin.random.Random

/**
 * 자체 추천 엔진 조립 (REC-001, ADR-0010). 도메인은 Spring을 모르므로 여기서 직접 만든다.
 *
 * 어떤 저장소·표·외부 API를 쓸지는 이 파일과 [RecommendationProperties]만 안다.
 * 날씨 추천 포트는 `curation.recommender=catalog`일 때만 이 엔진으로 바뀐다.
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
        maxPerArtist = properties.maxPerArtist,
        randomize = properties.randomize,
        subgenreWeight = properties.subgenreWeight,
        categoryWeight = properties.categoryWeight,
        moodWeightInSimilarity = properties.moodWeightInSimilarity,
    )

    @Bean
    fun trackCatalog(): TrackCatalog = SqliteTrackCatalog(properties.catalogPath)

    // --- 표 파일 (형식이 틀리면 기동 실패) ---

    @Bean
    fun genreTaxonomyTable(): GenreTaxonomyTable = read(properties.tables.taxonomy, GenreTaxonomyTable::class.java)

    @Bean
    fun genreMoodTableFile(): GenreMoodTableFile = read(properties.tables.mood, GenreMoodTableFile::class.java)

    @Bean
    fun genreTaxonomy(table: GenreTaxonomyTable, catalog: TrackCatalog, clock: Clock): GenreTaxonomy {
        val parents = CachedGenreParents(catalog, clock)
        return FileGenreTaxonomy(table, parentLookup = parents::parentsOf)
    }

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

    /** 첫 스냅샷은 저장된 카탈로그로 만든다. 비어 있어도 기동은 성공하고, 추천은 TRACKS_UNAVAILABLE로 실패한다 */
    @Bean
    fun catalogSnapshotHolder(catalog: TrackCatalog, vectorizer: TrackVectorizer) =
        CatalogSnapshotHolder(CatalogSnapshot(catalog.loadAll(), vectorizer))

    @Bean
    fun scoringPolicy(settings: RecommendationSettings): ScoringPolicy = NoveltyDecayScoring(settings.lambda)

    // Random.Default는 스레드 안전하다
    @Bean
    fun trackSelector(settings: RecommendationSettings) = TrackSelector(settings, Random.Default)

    @Bean
    @ConditionalOnProperty(name = ["curation.recommender"], havingValue = "catalog")
    fun catalogWeatherRecommender(
        snapshots: CatalogSnapshotHolder,
        moodMapper: WeatherMoodMapper,
        scoring: ScoringPolicy,
        selector: TrackSelector,
        clock: Clock,
    ): TrackRecommender = CatalogWeatherRecommender(snapshots, moodMapper, scoring, selector, clock)

    @Bean
    fun similarTrackRecommender(
        snapshots: CatalogSnapshotHolder,
        vectorizer: TrackVectorizer,
        genreSource: GenreSource,
        scoring: ScoringPolicy,
        selector: TrackSelector,
        settings: RecommendationSettings,
    ): SimilarTrackRecommender = CatalogSimilarTrackRecommender(
        snapshots, vectorizer, genreSource, CosineGenreSimilarity, scoring, selector, settings,
    )

    // --- 수집 ---

    @Bean
    fun genreSource(restClientBuilder: RestClient.Builder, clock: Clock): GenreSource {
        val musicbrainz = properties.musicbrainz
        val limiter = MusicBrainzRateLimiter(musicbrainz.minInterval, clock)
        val requestFactory = ClientHttpRequestFactoryBuilder.detect()
            .build(ClientHttpRequestFactorySettings.defaults().withReadTimeout(musicbrainz.readTimeout))
        return MusicBrainzGenreSource(
            restClientBuilder.requestFactory(requestFactory), musicbrainz.baseUrl, musicbrainz.userAgent, limiter,
        )
    }

    @Bean
    fun appleChartTrackSource(restClientBuilder: RestClient.Builder): AppleChartTrackSource {
        val apple = properties.apple
        return AppleChartTrackSource(restClientBuilder, apple.rssBaseUrl, apple.chartCountries, apple.chartSize)
    }

    @Bean
    fun itunesArtistTrackSource(restClientBuilder: RestClient.Builder): ITunesArtistTrackSource {
        val apple = properties.apple
        val artists = read(properties.tables.seedArtists, SeedArtistsTable::class.java).artists
        return ITunesArtistTrackSource(
            restClientBuilder, apple.itunesBaseUrl, apple.itunesCountry, artists, apple.perArtist, apple.minInterval,
        )
    }

    @Bean
    fun refreshCatalogUseCase(
        chart: AppleChartTrackSource,
        itunes: ITunesArtistTrackSource,
        genreSource: GenreSource,
        catalog: TrackCatalog,
        snapshots: CatalogSnapshotHolder,
        vectorizer: TrackVectorizer,
        clock: Clock,
    ) = RefreshCatalogUseCase(listOf(chart, itunes), genreSource, catalog, snapshots, vectorizer, clock)

    private fun <T> read(location: String, type: Class<T>): T = TableFiles.read(location, type, objectMapper)
}
