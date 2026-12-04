package com.musicsearch.back.api.curation

import com.musicsearch.back.domain.curation.CurateMusicForWeatherUseCase
import com.musicsearch.back.domain.track.MusicApp
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

/**
 * 날씨 기반 추천 API (WTR-005). 로직은 UseCase에 있고, 이 클래스는 요청을 넘기고 응답 모양으로 바꿀 뿐이다.
 *
 * `lat`, `lon`이 없거나 숫자가 아니면 Spring이 이 메서드에 들어오기 전에 예외를 던지고,
 * 범위 검증은 UseCase(GridCoordinate)가, `app` 값 검증은 [MusicApp.of]가 한다 (SET-002). 모든 실패는 [ApiExceptionHandler]가 COM-008 형식으로 바꾼다.
 */
@RestController
@RequestMapping("/api/v1/curation")
class WeatherCurationController(
    private val curateMusicForWeather: CurateMusicForWeatherUseCase,
) {

    @GetMapping("/weather")
    fun weather(
        @RequestParam("lat") latitude: Double,
        @RequestParam("lon") longitude: Double,
        @RequestParam("app", required = false) app: String?,
    ): WeatherCurationResponse = curateMusicForWeather.execute(latitude, longitude, MusicApp.of(app)).toResponse()
}
