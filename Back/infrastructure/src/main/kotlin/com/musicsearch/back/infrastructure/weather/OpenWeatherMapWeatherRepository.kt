package com.musicsearch.back.infrastructure.weather

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherRepository
import com.musicsearch.back.infrastructure.config.WeatherProperties
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException

/**
 * OpenWeatherMap 어댑터: 도메인 포트 [WeatherRepository]의 구현체 (ADR-0002, WTR-003).
 * 타임아웃(COM-006)은 spring.http.client.* 설정으로 적용된다.
 */
@Component
class OpenWeatherMapWeatherRepository(
    private val properties: WeatherProperties,
    restClientBuilder: RestClient.Builder,
) : WeatherRepository {

    private val restClient: RestClient = restClientBuilder.baseUrl(properties.baseUrl).build()

    override fun fetchCurrentWeather(latitude: Double, longitude: Double): Weather {
        val response = try {
            restClient.get()
                .uri { uri ->
                    uri.path(WEATHER_PATH)
                        .queryParam("lat", latitude)
                        .queryParam("lon", longitude)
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
        return (response ?: throw failure("빈 응답")).toDomain()
    }

    // 외부 예외를 도메인 에러로 변환한다. URL에 appid(키)가 포함되므로 원인 예외 메시지는 남기지 않는다 (COM-005)
    private fun failure(reason: String): SourceUnavailableException {
        log.warn("날씨 API 호출 실패: {}", reason)
        return SourceUnavailableException(SourceKind.WEATHER, SOURCE, reason)
    }

    private companion object {
        const val SOURCE = "weather"
        const val WEATHER_PATH = "/data/2.5/weather"
        const val UNITS = "metric"
        val log = LoggerFactory.getLogger(OpenWeatherMapWeatherRepository::class.java)
    }
}
