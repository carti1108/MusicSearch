package com.musicsearch.back.api.curation

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.curation.CurateMusicForWeatherUseCase
import com.musicsearch.back.domain.curation.CurationCache
import com.musicsearch.back.domain.curation.GridCoordinate
import com.musicsearch.back.domain.curation.TrackEnrichment
import com.musicsearch.back.domain.curation.WeatherCuration
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import com.musicsearch.back.domain.track.TrackRecommender
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import com.musicsearch.back.domain.weather.WeatherRepository
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse

/**
 * 서버를 띄우지 않고(standalone MockMvc) 요청부터 JSON 응답까지 확인한다.
 * 진짜 UseCase에 가짜 포트를 꽂아서, API 계층이 도메인 결과와 실패를 COM-008 형식으로 바꾸는지 본다.
 */
class WeatherCurationApiTests {

    private val weather = Weather(WeatherCondition.RAIN, 12.34, "Seoul", "light rain", "10d")
    private val fullTrack = Track(
        id = "id-1", title = "Song", artist = "Artist", mbid = "mbid-1",
        imageUrl = "https://i/640.jpg", thumbnailUrl = "https://i/64.jpg",
        albumTitle = "Album", albumType = "single", releaseDate = "2021-05",
        link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
    )
    private val bareTrack = Track(id = "id-2", title = "Bare", artist = "Artist", mbid = null, imageUrl = null)

    private var weatherFailure: RuntimeException? = null
    private var tracksFailure: RuntimeException? = null
    private val weatherCalls = mutableListOf<Pair<Double, Double>>()

    private val useCase = CurateMusicForWeatherUseCase(
        weatherRepository = object : WeatherRepository {
            override fun fetchCurrentWeather(latitude: Double, longitude: Double): Weather {
                weatherCalls += latitude to longitude
                weatherFailure?.let { throw it }
                return weather
            }
        },
        trackRecommender = object : TrackRecommender {
            override fun recommend(weather: Weather, limit: Int): List<Track> {
                tracksFailure?.let { throw it }
                return listOf(fullTrack, bareTrack)
            }
        },
        enrichment = TrackEnrichment(
            listOf(
                object : TrackMetadataEnricher {
                    override val app = MusicApp.SPOTIFY
                    override fun enrich(tracks: List<Track>): List<Track> = tracks
                },
            ),
        ),
        cache = object : CurationCache {
            override fun get(coordinate: GridCoordinate, app: MusicApp): WeatherCuration? = null
            override fun put(coordinate: GridCoordinate, app: MusicApp, curation: WeatherCuration, ttl: Duration) = Unit
        },
    )

    private val mockMvc: MockMvc = MockMvcBuilders
        .standaloneSetup(WeatherCurationController(useCase))
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    @Test
    fun `성공하면 WTR-005 스키마로 응답하고 값이 없는 필드도 null로 내려간다`() {
        mockMvc.perform(get("/api/v1/curation/weather").param("lat", "37.5665").param("lon", "126.978"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """
                    {
                      "weather": {"condition": "rain", "temperature": 12.34, "cityName": "Seoul",
                                  "description": "light rain", "iconCode": "10d"},
                      "tracks": [
                        {"id": "id-1", "mbid": "mbid-1", "title": "Song", "artist": "Artist",
                         "imageUrl": "https://i/640.jpg", "thumbnailUrl": "https://i/64.jpg",
                         "albumTitle": "Album", "albumType": "single", "releaseDate": "2021-05",
                         "spotifyUrl": "https://open.spotify.com/track/abc",
                         "link": {"url": "https://open.spotify.com/track/abc", "kind": "track"}},
                        {"id": "id-2", "mbid": null, "title": "Bare", "artist": "Artist",
                         "imageUrl": null, "thumbnailUrl": null, "albumTitle": null, "albumType": null,
                         "releaseDate": null, "spotifyUrl": null,
                         "link": {"url": "https://open.spotify.com/search/Bare%20Artist", "kind": "search"}}
                      ]
                    }
                    """.trimIndent(),
                    true, // 엄격 비교: 필드가 빠지거나 더 있어도 실패한다 (moodTag 미포함 확인)
                ),
            )

        assertEquals(listOf(37.57 to 126.98), weatherCalls) // 외부 호출에는 격자 좌표를 쓴다 (WTR-006)
    }

    @Test
    fun `apple-music이면 검색 링크만 붙고 spotifyUrl은 null이다`() {
        mockMvc.perform(get("/api/v1/curation/weather").param("lat", "37.5665").param("lon", "126.978").param("app", "apple-music"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """
                    {"tracks": [
                      {"title": "Song", "spotifyUrl": null,
                       "link": {"url": "https://music.apple.com/search?term=Song%20Artist", "kind": "search"}},
                      {"title": "Bare", "spotifyUrl": null,
                       "link": {"url": "https://music.apple.com/search?term=Bare%20Artist", "kind": "search"}}
                    ]}
                    """.trimIndent(),
                ),
            )
    }

    @Test
    fun `모르는 app이면 400 INVALID_REQUEST`() {
        expectError(
            get("/api/v1/curation/weather").param("lat", "37.5665").param("lon", "126.978").param("app", "melon"),
            400, "INVALID_REQUEST", "요청 형식이 올바르지 않습니다.",
        )
    }

    @Test
    fun `lat가 없으면 400 INVALID_REQUEST`() {
        expectError(get("/api/v1/curation/weather").param("lon", "126.978"), 400, "INVALID_REQUEST", "요청 형식이 올바르지 않습니다.")
    }

    @Test
    fun `lat가 숫자가 아니면 400 INVALID_REQUEST`() {
        expectError(
            get("/api/v1/curation/weather").param("lat", "abc").param("lon", "126.978"),
            400, "INVALID_REQUEST", "요청 형식이 올바르지 않습니다.",
        )
    }

    @Test
    fun `범위를 벗어난 좌표는 400 INVALID_COORDINATE`() {
        expectError(
            get("/api/v1/curation/weather").param("lat", "91").param("lon", "126.978"),
            400, "INVALID_COORDINATE", "위치 정보가 올바르지 않습니다.",
        )
    }

    @Test
    fun `NaN도 400 INVALID_COORDINATE`() {
        expectError(
            get("/api/v1/curation/weather").param("lat", "NaN").param("lon", "126.978"),
            400, "INVALID_COORDINATE", "위치 정보가 올바르지 않습니다.",
        )
    }

    @Test
    fun `날씨 조회 실패는 502 WEATHER_UNAVAILABLE이고 외부 사정은 본문에 없다`() {
        weatherFailure = SourceUnavailableException(SourceKind.WEATHER, "weather", "HTTP 503")

        val body = expectError(validRequest(), 502, "WEATHER_UNAVAILABLE", "날씨 정보를 불러오지 못했습니다.")

        assertFalse(body.contains("503") || body.contains("weather 소스"), "내부 사정이 노출됨: $body")
    }

    @Test
    fun `곡 조회 실패는 502 TRACKS_UNAVAILABLE`() {
        tracksFailure = SourceUnavailableException(SourceKind.TRACKS, "catalog-weather", "날씨 무드에 맞는 곡 없음")

        val body = expectError(validRequest(), 502, "TRACKS_UNAVAILABLE", "추천 곡을 불러오지 못했습니다.")

        assertFalse(body.contains("catalog-weather") || body.contains("무드"), "내부 사정이 노출됨: $body")
    }

    @Test
    fun `예상하지 못한 예외는 500 INTERNAL_ERROR이고 예외 메시지는 본문에 없다`() {
        weatherFailure = IllegalStateException("secret-internal-detail")

        val body = expectError(
            validRequest(), 500, "INTERNAL_ERROR", "일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.",
        )

        assertFalse(body.contains("secret-internal-detail"), "예외 메시지가 노출됨: $body")
    }

    @Test
    fun `보강 종류의 장애는 응답으로 나가지 않으므로 나가더라도 500 INTERNAL_ERROR`() {
        weatherFailure = SourceUnavailableException(SourceKind.METADATA, "spotify", "HTTP 500")

        expectError(validRequest(), 500, "INTERNAL_ERROR", "일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.")
    }

    @Test
    fun `없는 경로는 404 NOT_FOUND`() {
        expectError(get("/api/v1/unknown"), 404, "NOT_FOUND", "요청한 기능을 찾을 수 없습니다.")
    }

    @Test
    fun `지원하지 않는 메서드도 404 NOT_FOUND`() {
        expectError(
            post("/api/v1/curation/weather").param("lat", "37.5").param("lon", "127"),
            404, "NOT_FOUND", "요청한 기능을 찾을 수 없습니다.",
        )
    }

    private fun validRequest() =
        get("/api/v1/curation/weather").param("lat", "37.5665").param("lon", "126.978")

    /** 상태 코드와 본문(code, message만)을 확인하고 본문 문자열을 돌려준다 */
    private fun expectError(
        request: org.springframework.test.web.servlet.RequestBuilder,
        httpStatus: Int,
        code: String,
        message: String,
    ): String {
        val result = mockMvc.perform(request)
            .andExpect(status().`is`(httpStatus))
            .andExpect(content().json("""{"code": "$code", "message": "$message"}""", true))
            .andReturn()
        return result.response.getContentAsString(Charsets.UTF_8)
    }
}
