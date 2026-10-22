package com.musicsearch.back.infrastructure.weather

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import com.musicsearch.back.infrastructure.config.WeatherProperties
import org.hamcrest.Matchers.startsWith
import org.springframework.http.HttpMethod
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.method
import org.springframework.test.web.client.match.MockRestRequestMatchers.queryParam
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class OpenWeatherMapWeatherRepositoryTests {

    private val apiKey = "test-key"
    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).build()
    private val repository = OpenWeatherMapWeatherRepository(
        WeatherProperties(baseUrl = "https://api.openweathermap.org", apiKey = apiKey),
        builder,
    )

    @Test
    fun `요청 파라미터를 보내고 응답을 도메인 Weather로 변환한다`() {
        server.expect(requestTo(startsWith("https://api.openweathermap.org/data/2.5/weather")))
            .andExpect(method(HttpMethod.GET))
            .andExpect(queryParam("lat", "37.57"))
            .andExpect(queryParam("lon", "126.98"))
            .andExpect(queryParam("units", "metric"))
            .andExpect(queryParam("appid", apiKey))
            .andRespond(
                withSuccess(
                    """
                    {
                      "weather": [{"id": 501, "main": "Rain", "description": "moderate rain", "icon": "10d"}],
                      "main": {"temp": 21.37, "feels_like": 21.5, "humidity": 80},
                      "name": "Seoul"
                    }
                    """.trimIndent(),
                    MediaType.APPLICATION_JSON,
                ),
            )

        val weather = repository.fetchCurrentWeather(37.57, 126.98)

        assertEquals(
            Weather(
                condition = WeatherCondition.RAIN,
                temperature = 21.37,
                cityName = "Seoul",
                description = "moderate rain",
                iconCode = "10d",
            ),
            weather,
        )
        server.verify()
    }

    @Test
    fun `weather 배열이 비어있으면 clear로 간주한다`() {
        server.expect(requestTo(startsWith("https://api.openweathermap.org/data/2.5/weather")))
            .andRespond(
                withSuccess(
                    """{"weather": [], "main": {"temp": 3.0}, "name": "Seoul"}""",
                    MediaType.APPLICATION_JSON,
                ),
            )

        val weather = repository.fetchCurrentWeather(37.57, 126.98)

        assertEquals(WeatherCondition.CLEAR, weather.condition)
        assertEquals("", weather.description)
        assertEquals("", weather.iconCode)
    }

    @Test
    fun `4xx 응답은 도메인 에러가 되고 메시지에 키가 없다`() {
        server.expect(requestTo(startsWith("https://api.openweathermap.org/data/2.5/weather")))
            .andRespond(withStatus(HttpStatus.UNAUTHORIZED))

        val e = assertFailsWith<SourceUnavailableException> { repository.fetchCurrentWeather(37.57, 126.98) }

        assertEquals(SourceKind.WEATHER, e.kind)
        assertEquals("weather", e.source)
        assertTrue(e.message!!.contains("401"))
        assertFalse(e.message!!.contains(apiKey), "예외 메시지에 API 키가 노출되면 안 된다 (COM-005)")
    }

    @Test
    fun `5xx 응답도 도메인 에러가 된다`() {
        server.expect(requestTo(startsWith("https://api.openweathermap.org/data/2.5/weather")))
            .andRespond(withStatus(HttpStatus.BAD_GATEWAY))

        val e = assertFailsWith<SourceUnavailableException> { repository.fetchCurrentWeather(37.57, 126.98) }

        assertTrue(e.message!!.contains("502"))
    }

    @Test
    fun `응답 JSON에 필수 필드가 없으면 도메인 에러가 된다`() {
        server.expect(requestTo(startsWith("https://api.openweathermap.org/data/2.5/weather")))
            .andRespond(withSuccess("""{"name": "Seoul"}""", MediaType.APPLICATION_JSON))

        val e = assertFailsWith<SourceUnavailableException> { repository.fetchCurrentWeather(37.57, 126.98) }

        assertFalse(e.message!!.contains(apiKey))
    }
}
