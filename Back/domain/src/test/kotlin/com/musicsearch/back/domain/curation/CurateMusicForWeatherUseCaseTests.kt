package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import com.musicsearch.back.domain.weather.WeatherRepository
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class CurateMusicForWeatherUseCaseTests {

    private val weather = Weather(WeatherCondition.CLEAR, 21.4, "Seoul", "clear sky", "01d")
    private val weatherRepository = FakeWeatherRepository(weather)
    private val recommender = FakeRecommender(listOf(track("A"), track("B")))
    private val enricher = FakeEnricher(EnrichMode.ALL)
    private val cache = InMemoryCache()

    private fun useCase() = CurateMusicForWeatherUseCase(weatherRepository, recommender, TrackEnrichment(listOf(enricher)), cache)

    @Test
    fun `캐시에 없으면 격자 좌표로 날씨를 받고 20곡을 추천받아 보강한 뒤 앱 기준으로 30분 저장한다`() {
        val result = useCase().execute(37.5665, 126.978)

        assertEquals(listOf(37.57 to 126.98), weatherRepository.calls)
        assertEquals(listOf(20), recommender.limits)
        assertEquals(weather, result.weather)
        assertEquals(listOf("thumb-A", "thumb-B"), result.tracks.map { it.thumbnailUrl })

        val saved = cache.saved.single()
        assertEquals("37.57:126.98", saved.coordinate.cacheKey())
        assertEquals(MusicApp.SPOTIFY, saved.app)
        assertEquals(result, saved.curation)
        assertEquals(Duration.ofMinutes(30), saved.ttl)
    }

    @Test
    fun `캐시에 있으면 외부 호출 없이 그대로 돌려준다`() {
        val cached = WeatherCuration(weather, listOf(track("Cached")))
        cache.preload(GridCoordinate.of(37.57, 126.98), MusicApp.SPOTIFY, cached)

        val result = useCase().execute(37.5665, 126.978)

        assertEquals(cached, result)
        assertTrue(weatherRepository.calls.isEmpty())
        assertTrue(recommender.limits.isEmpty())
        assertTrue(cache.saved.isEmpty())
    }

    @Test
    fun `날씨 조회가 실패하면 예외가 그대로 올라가고 저장하지 않는다`() {
        weatherRepository.failure = SourceUnavailableException(SourceKind.WEATHER, "weather", "HTTP 503")

        assertFailsWith<SourceUnavailableException> { useCase().execute(37.5665, 126.978) }
        assertTrue(cache.saved.isEmpty())
    }

    @Test
    fun `곡 추천이 실패하면 예외가 그대로 올라가고 저장하지 않는다`() {
        recommender.failure = SourceUnavailableException(SourceKind.TRACKS, "catalog-weather", "날씨 무드에 맞는 곡 없음")

        assertFailsWith<SourceUnavailableException> { useCase().execute(37.5665, 126.978) }
        assertTrue(cache.saved.isEmpty())
    }

    @Test
    fun `보강이 한 곡도 되지 않으면 5분만 저장한다`() {
        enricher.mode = EnrichMode.NONE

        useCase().execute(37.5665, 126.978)

        assertEquals(Duration.ofMinutes(5), cache.saved.single().ttl)
    }

    @Test
    fun `일부만 보강돼도 곡을 빼지 않고 못 찾은 곡에는 검색 링크를 붙여 30분 저장한다`() {
        enricher.mode = EnrichMode.FIRST_ONLY

        val result = useCase().execute(37.5665, 126.978)

        assertEquals(listOf("A", "B"), result.tracks.map { it.title }) // 이미지 출처가 곡을 좌우하지 않는다 (WTR-011)
        assertEquals(listOf(TrackLink.Kind.TRACK, TrackLink.Kind.SEARCH), result.tracks.map { it.link?.kind })
        assertEquals(Duration.ofMinutes(30), cache.saved.single().ttl)
    }

    @Test
    fun `어댑터가 없는 앱은 보강 없이 검색 링크만 붙이고 30분 저장한다`() {
        val result = useCase().execute(37.5665, 126.978, MusicApp.APPLE_MUSIC)

        assertTrue(result.tracks.all { it.thumbnailUrl == null && it.link?.app == MusicApp.APPLE_MUSIC })
        assertTrue(result.tracks.all { it.link?.kind == TrackLink.Kind.SEARCH })
        assertEquals(MusicApp.APPLE_MUSIC, cache.saved.single().app)
        assertEquals(Duration.ofMinutes(30), cache.saved.single().ttl)
    }

    @Test
    fun `같은 격자라도 앱이 다르면 캐시를 따로 쓴다`() {
        useCase().execute(37.5665, 126.978, MusicApp.SPOTIFY)
        useCase().execute(37.5665, 126.978, MusicApp.APPLE_MUSIC)
        useCase().execute(37.5665, 126.978, MusicApp.SPOTIFY)

        assertEquals(2, weatherRepository.calls.size)
    }

    @Test
    fun `한 곡도 보강되지 않으면 원본을 그대로 응답한다`() {
        enricher.mode = EnrichMode.NONE

        val result = useCase().execute(37.5665, 126.978)

        assertEquals(listOf("A", "B"), result.tracks.map { it.title })
    }

    @Test
    fun `좌표가 잘못되면 캐시도 외부 호출도 거치지 않는다`() {
        assertFailsWith<InvalidCoordinateException> { useCase().execute(91.0, 0.0) }
        assertEquals(0, cache.getCalls)
        assertTrue(weatherRepository.calls.isEmpty())
    }

    // --- 손으로 만든 가짜 객체 (iOS에서 protocol을 채택한 Mock을 직접 만드는 것과 같다) ---

    private fun track(title: String) = Track(id = "id-$title", title = title, artist = "Artist", mbid = null, imageUrl = null)

    private class FakeWeatherRepository(private val weather: Weather) : WeatherRepository {
        val calls = mutableListOf<Pair<Double, Double>>()
        var failure: RuntimeException? = null

        override fun fetchCurrentWeather(latitude: Double, longitude: Double): Weather {
            calls += latitude to longitude
            failure?.let { throw it }
            return weather
        }
    }

    private class FakeRecommender(private val tracks: List<Track>) : TrackRecommender {
        val limits = mutableListOf<Int>()
        var failure: RuntimeException? = null

        override fun recommend(weather: Weather, limit: Int): List<Track> {
            limits += limit
            failure?.let { throw it }
            return tracks
        }
    }

    private enum class EnrichMode { ALL, FIRST_ONLY, NONE }

    private class FakeEnricher(var mode: EnrichMode) : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY

        override fun enrich(tracks: List<Track>): List<Track> = tracks.mapIndexed { index, track ->
            val shouldEnrich = when (mode) {
                EnrichMode.ALL -> true
                EnrichMode.FIRST_ONLY -> index == 0
                EnrichMode.NONE -> false
            }
            if (!shouldEnrich) {
                track
            } else {
                track.copy(thumbnailUrl = "thumb-${track.title}", link = TrackLink(app, "https://s/${track.title}", TrackLink.Kind.TRACK))
            }
        }
    }

    private class InMemoryCache : CurationCache {
        data class Saved(val coordinate: GridCoordinate, val app: MusicApp, val curation: WeatherCuration, val ttl: Duration)

        private val store = mutableMapOf<Pair<GridCoordinate, MusicApp>, WeatherCuration>()
        val saved = mutableListOf<Saved>()
        var getCalls = 0

        fun preload(coordinate: GridCoordinate, app: MusicApp, curation: WeatherCuration) {
            store[coordinate to app] = curation
        }

        override fun get(coordinate: GridCoordinate, app: MusicApp): WeatherCuration? {
            getCalls++
            return store[coordinate to app]
        }

        override fun put(coordinate: GridCoordinate, app: MusicApp, curation: WeatherCuration, ttl: Duration) {
            saved += Saved(coordinate, app, curation, ttl)
            store[coordinate to app] = curation
        }
    }
}
