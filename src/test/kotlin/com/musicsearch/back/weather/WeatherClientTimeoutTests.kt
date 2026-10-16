package com.musicsearch.back.weather

import com.musicsearch.back.common.ExternalApiException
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

/** COM-006 실증: 5초 걸리는 서버를 호출하면 응답 대기 타임아웃(3초)에 실패해야 한다 */
@SpringBootTest
@ActiveProfiles("test")
class WeatherClientTimeoutTests(
    @Autowired private val client: WeatherClient,
) {

    @Test
    fun `응답이 3초를 넘기면 타임아웃으로 ExternalApiException이 된다`() {
        val elapsedMs = measureTimeMillis {
            assertFailsWith<ExternalApiException> { client.fetchWeather(37.57, 126.98) }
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
