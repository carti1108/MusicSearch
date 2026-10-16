package com.musicsearch.back.weather

import com.musicsearch.back.common.ExternalApiException
import com.musicsearch.back.config.WeatherProperties
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException

/**
 * OpenWeatherMap 현재 날씨 조회 (WTR-003).
 * 전달받은 좌표를 그대로 사용한다. 격자화는 호출하는 쪽의 책임이다 (WTR-006).
 * 타임아웃(COM-006)은 spring.http.client.* 설정으로 적용된다.
 */
@Component
class WeatherClient(
    private val properties: WeatherProperties,
    restClientBuilder: RestClient.Builder,
) {
    private val restClient: RestClient = restClientBuilder.baseUrl(properties.baseUrl).build()

    fun fetchWeather(lat: Double, lon: Double): WeatherSummary {
        val response = try {
            restClient.get()
                .uri { uri ->
                    uri.path(WEATHER_PATH)
                        .queryParam("lat", lat)
                        .queryParam("lon", lon)
                        .queryParam("units", UNITS)
                        .queryParam("appid", properties.apiKey)
                        .build()
                }
                .retrieve()
                .body(OpenWeatherResponse::class.java)
        } catch (e: RestClientResponseException) {
            throw failure("HTTP ${e.statusCode.value()}")
        } catch (e: RestClientException) {
            throw failure(e.javaClass.simpleName)
        }
        return (response ?: throw failure("빈 응답")).toSummary()
    }

    // URL에 appid(키)가 포함되므로 원인 예외 메시지는 로그/예외에 남기지 않는다 (COM-005)
    private fun failure(reason: String): ExternalApiException {
        log.warn("날씨 API 호출 실패: {}", reason)
        return ExternalApiException(SERVICE, reason)
    }

    private companion object {
        const val SERVICE = "weather"
        const val WEATHER_PATH = "/data/2.5/weather"
        const val UNITS = "metric"
        val log = LoggerFactory.getLogger(WeatherClient::class.java)
    }
}
