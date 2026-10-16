package com.musicsearch.back.infrastructure.weather

import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.WeatherRepository
import com.sun.net.httpserver.HttpServer
import org.junit.jupiter.api.AfterAll
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.context.DynamicPropertyRegistry
import org.springframework.test.context.DynamicPropertySource
import java.net.InetSocketAddress
import kotlin.system.measureTimeMillis
import kotlin.test.Test
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

/**
 * COM-006 실증: 5초 걸리는 서버를 호출하면 응답 대기 타임아웃(3초)에 실패해야 한다.
 * 도메인 포트(WeatherRepository)로 주입받아, 조립된 어댑터가 설정까지 포함해 동작하는지 확인한다 (ADR-0002).
 */
@SpringBootTest
@ActiveProfiles("test")
class WeatherRepositoryTimeoutTests(
    @Autowired private val weatherRepository: WeatherRepository,
) {

    @Test
    fun `응답이 3초를 넘기면 타임아웃으로 도메인 에러가 된다`() {
        val elapsedMs = measureTimeMillis {
            assertFailsWith<SourceUnavailableException> { weatherRepository.fetchCurrentWeather(37.57, 126.98) }
        }

        assertTrue(elapsedMs >= 2_500, "3초 타임아웃 전에 실패함: ${elapsedMs}ms")
        assertTrue(elapsedMs < 4_500, "타임아웃이 적용되지 않음: ${elapsedMs}ms")
    }

    companion object {
        private val slowServer: HttpServer = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0).apply {
            createContext("/") { exchange ->
                Thread.sleep(5_000)
                exchange.sendResponseHeaders(200, -1)
                exchange.close()
            }
            start()
        }

        @JvmStatic
        @DynamicPropertySource
        fun overrideBaseUrl(registry: DynamicPropertyRegistry) {
            registry.add("weather.base-url") { "http://127.0.0.1:${slowServer.address.port}" }
        }

        @JvmStatic
        @AfterAll
        fun stopServer() {
            slowServer.stop(0)
        }
    }
}
