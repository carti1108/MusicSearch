package com.musicsearch.back.curation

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
import com.ninjasquad.springmockk.MockkBean
import io.mockk.every
import io.mockk.verify
import org.junit.jupiter.api.BeforeEach
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.data.redis.core.StringRedisTemplate
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.context.DynamicPropertyRegistry
import org.springframework.test.context.DynamicPropertySource
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.testcontainers.containers.GenericContainer
import org.testcontainers.junit.jupiter.Container
import org.testcontainers.junit.jupiter.Testcontainers
import org.testcontainers.utility.DockerImageName
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

/**
 * 진짜 Redis 컨테이너와 전체 Spring 컨텍스트로 캐시 흐름을 확인한다 (WTR-006).
 * 외부 API(날씨, 추천, 보강)만 가짜로 바꾸어 호출 횟수를 센다.
 *
 * Docker가 없는 환경에서는 이 클래스 전체가 건너뛰어진다(disabledWithoutDocker).
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Testcontainers(disabledWithoutDocker = true)
class CurationCacheIntegrationTests(
    @Autowired private val mockMvc: MockMvc,
    @Autowired private val redis: StringRedisTemplate,
) {

    @MockkBean
    lateinit var weatherRepository: WeatherRepository

    @MockkBean
    lateinit var trackRecommender: TrackRecommender

    @MockkBean
    lateinit var metadataEnricher: TrackMetadataEnricher

    private val weather = Weather(WeatherCondition.CLOUDS, 24.5, "Seoul", "broken clouds", "04d")
    private val recommended = listOf(
        Track(id = "id-A", title = "A", artist = "Artist", mbid = null, imageUrl = null),
        Track(id = "id-B", title = "B", artist = "Artist", mbid = null, imageUrl = null),
    )

    private val seoulKey = "curation:weather:v3:spotify:37.57:126.98"

    @BeforeEach
    fun setUp() {
        redis.keys("curation:*").takeIf { it.isNotEmpty() }?.let { redis.delete(it) }
        every { weatherRepository.fetchCurrentWeather(any(), any()) } returns weather
        every { trackRecommender.recommend(any(), any()) } returns recommended
        every { metadataEnricher.app } returns MusicApp.SPOTIFY
        every { metadataEnricher.enrich(any()) } answers {
            firstArg<List<Track>>().map {
                val link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/${it.title}", TrackLink.Kind.TRACK)
                it.copy(thumbnailUrl = "https://i/${it.title}.jpg", link = link)
            }
        }
    }

    private fun requestSeoul(lat: Double = 37.5665, lon: Double = 126.978): String =
        mockMvc.perform(get("/api/v1/curation/weather").param("lat", "$lat").param("lon", "$lon"))
            .andExpect(status().isOk)
            .andReturn().response.getContentAsString(Charsets.UTF_8)

    @Test
    fun `첫 요청은 외부 API를 호출해 v3 키로 30분 저장하고, 같은 격자의 다음 요청은 외부 호출 없이 같은 응답을 준다`() {
        val first = requestSeoul()

        verify(exactly = 1) { weatherRepository.fetchCurrentWeather(37.57, 126.98) } // 격자 좌표로 호출
        val ttl = assertNotNull(redis.getExpire(seoulKey), "v3 키로 저장되어야 한다")
        assertTrue(ttl in 1_700..1_800, "TTL이 30분 근처여야 한다: ${ttl}초")

        val second = requestSeoul(lat = 37.5701, lon = 126.9849) // 좌표는 다르지만 같은 격자

        assertEquals(first, second)
        verify(exactly = 1) { weatherRepository.fetchCurrentWeather(any(), any()) } // 여전히 1회
        verify(exactly = 1) { trackRecommender.recommend(any(), any()) }
        verify(exactly = 1) { metadataEnricher.enrich(any()) }
    }

    @Test
    fun `다른 격자는 따로 저장되고 외부 API를 다시 호출한다`() {
        requestSeoul()
        requestSeoul(lat = 35.1796, lon = 129.0756) // 부산

        verify(exactly = 2) { weatherRepository.fetchCurrentWeather(any(), any()) }
        assertEquals(
            setOf(seoulKey, "curation:weather:v3:spotify:35.18:129.08"),
            redis.keys("curation:*"),
        )
    }

    @Test
    fun `보강이 한 곡도 되지 않으면 5분만 저장한다`() {
        every { metadataEnricher.enrich(any()) } answers { firstArg() } // 원본 그대로

        requestSeoul()

        val ttl = assertNotNull(redis.getExpire(seoulKey))
        assertTrue(ttl in 250..300, "TTL이 5분 근처여야 한다: ${ttl}초")
    }

    @Test
    fun `날씨 조회가 실패하면 502를 주고 Redis에는 아무것도 저장하지 않는다`() {
        every { weatherRepository.fetchCurrentWeather(any(), any()) } throws
            SourceUnavailableException(SourceKind.WEATHER, "weather", "HTTP 503")

        mockMvc.perform(get("/api/v1/curation/weather").param("lat", "37.5665").param("lon", "126.978"))
            .andExpect(status().isBadGateway)
            .andExpect(jsonPath("$.code").value("WEATHER_UNAVAILABLE"))

        assertTrue(redis.keys("curation:*").isEmpty(), "실패한 요청은 캐시되면 안 된다")
    }

    @Test
    fun `형식이 깨진 값이 저장되어 있으면 Miss로 보고 새로 만들어 덮어쓴다`() {
        redis.opsForValue().set(seoulKey, "{broken")

        requestSeoul()

        verify(exactly = 1) { weatherRepository.fetchCurrentWeather(any(), any()) }
        val stored = assertNotNull(redis.opsForValue().get(seoulKey))
        assertTrue(stored.contains("\"title\":\"A\""), "정상 JSON으로 다시 저장되어야 한다: $stored")
    }

    @Test
    fun `옛 v2 키의 값은 읽지 않는다`() {
        redis.opsForValue().set(
            "curation:weather:v2:37.57:126.98",
            """{"weather":{"condition":"RAIN","temperature":1.0,"cityName":"Old","description":"","iconCode":""},"tracks":[]}""",
        )

        requestSeoul()

        verify(exactly = 1) { weatherRepository.fetchCurrentWeather(any(), any()) } // v2를 읽지 않고 새로 만듦
    }

    companion object {
        @Container
        @JvmStatic
        val redisContainer: GenericContainer<*> =
            GenericContainer(DockerImageName.parse("redis:7-alpine")).withExposedPorts(6379)

        @DynamicPropertySource
        @JvmStatic
        fun redisProperties(registry: DynamicPropertyRegistry) {
            registry.add("spring.data.redis.host") { redisContainer.host }
            registry.add("spring.data.redis.port") { redisContainer.getMappedPort(6379) }
        }
    }
}
