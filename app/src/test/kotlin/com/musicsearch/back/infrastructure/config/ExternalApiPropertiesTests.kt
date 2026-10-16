package com.musicsearch.back.infrastructure.config

import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import kotlin.test.assertEquals

@SpringBootTest
@ActiveProfiles("test")
class ExternalApiPropertiesTests(
    @Autowired private val weather: WeatherProperties,
    @Autowired private val lastFm: LastFmProperties,
    @Autowired private val spotify: SpotifyProperties,
) {

    @Test
    fun `yml 설정이 타입이 있는 객체로 바인딩된다`() {
        assertEquals("https://api.openweathermap.org", weather.baseUrl)
        assertEquals("test-weather-key", weather.apiKey)

        assertEquals("https://ws.audioscrobbler.com", lastFm.baseUrl)
        assertEquals("test-lastfm-key", lastFm.apiKey)

        assertEquals("https://accounts.spotify.com", spotify.accountsUrl)
        assertEquals("https://api.spotify.com", spotify.apiUrl)
        assertEquals("test-spotify-client-id", spotify.clientId)
        assertEquals("test-spotify-client-secret", spotify.clientSecret)
    }
}
