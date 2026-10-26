package com.musicsearch.back.config

import com.musicsearch.back.domain.catalog.RefreshCatalogUseCase
import com.musicsearch.back.infrastructure.config.RecommendationProperties
import org.slf4j.LoggerFactory
import org.springframework.boot.SpringApplication
import org.springframework.boot.context.event.ApplicationReadyEvent
import org.springframework.context.ApplicationContext
import org.springframework.context.annotation.Configuration
import org.springframework.context.event.EventListener
import org.springframework.scheduling.annotation.EnableScheduling
import org.springframework.scheduling.annotation.Scheduled
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread
import kotlin.system.exitProcess

/**
 * 보조 수집(Apple 차트·iTunes·MusicBrainz) 실행 시점 (REC-001 3절). 자동 실행은 기본 꺼짐이다(ADR-0011).
 *
 * - 매주 `recommendation.refresh.cron`
 * - 기동 시 마지막 수집이 `max-age`보다 오래됐으면 별도 스레드로 (기동을 막지 않음)
 * - `--recommendation.refresh.run-once=true`면 기동 후 한 번 실행하고 종료 (초기 적재용, 중단 후 다시 실행하면 이어서 진행).
 *   실패하면 종료 코드 1. 웹 서버가 필요 없으면 `--spring.main.web-application-type=none`을 함께 준다
 *
 * 수집은 동시에 하나만 돈다.
 */
@Configuration
@EnableScheduling
class CatalogRefreshScheduler(
    private val refreshCatalog: RefreshCatalogUseCase,
    private val properties: RecommendationProperties,
    private val context: ApplicationContext,
) {
    private val running = AtomicBoolean(false)

    @Scheduled(cron = "\${recommendation.refresh.cron:-}")
    fun weekly() {
        runExclusively("주간")
    }

    @EventListener(ApplicationReadyEvent::class)
    fun onReady() {
        val refresh = properties.refresh
        when {
            refresh.runOnce -> {
                val succeeded = runExclusively("수동 1회")
                exitProcess(SpringApplication.exit(context, { if (succeeded) 0 else 1 }))
            }
            refresh.onStartup && refreshCatalog.isStale(refresh.maxAge) ->
                thread(name = "catalog-refresh", isDaemon = true) { runExclusively("기동 시") }
        }
    }

    /** @return 수집이 예외 없이 끝났으면 true */
    private fun runExclusively(trigger: String): Boolean {
        if (!running.compareAndSet(false, true)) {
            log.info("카탈로그 수집이 이미 실행 중이라 건너뜀 ({})", trigger)
            return false
        }
        return try {
            log.info("카탈로그 수집 시작 ({})", trigger)
            val report = refreshCatalog.execute()
            log.info("카탈로그 수집 완료 ({}): {}", trigger, report)
            true
        } catch (e: Exception) {
            log.error("카탈로그 수집 실패 ({})", trigger, e)
            false
        } finally {
            running.set(false)
        }
    }

    private companion object {
        val log = LoggerFactory.getLogger(CatalogRefreshScheduler::class.java)
    }
}
