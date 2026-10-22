package com.musicsearch.back.infrastructure.config

import jakarta.validation.constraints.NotBlank
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.validation.annotation.Validated

// 키 값이 로그에 찍히지 않도록 data class를 쓰지 않는다 (toString에 필드가 노출됨, COM-005)

@Validated
@ConfigurationProperties(prefix = "weather")
class WeatherProperties(
    @field:NotBlank val baseUrl: String,
    @field:NotBlank val apiKey: String,
)

@Validated
@ConfigurationProperties(prefix = "lastfm")
class LastFmProperties(
    @field:NotBlank val baseUrl: String,
    @field:NotBlank val apiKey: String,
)

@Validated
@ConfigurationProperties(prefix = "spotify")
class SpotifyProperties(
    @field:NotBlank val accountsUrl: String,
    @field:NotBlank val apiUrl: String,
    @field:NotBlank val clientId: String,
    @field:NotBlank val clientSecret: String,
)
