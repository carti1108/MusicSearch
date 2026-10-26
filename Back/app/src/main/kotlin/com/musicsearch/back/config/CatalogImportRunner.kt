package com.musicsearch.back.config

import com.musicsearch.back.domain.catalog.ImportCatalogUseCase
import com.musicsearch.back.infrastructure.config.RecommendationProperties
import com.musicsearch.back.infrastructure.discogs.DiscogsDumpReader
import org.slf4j.LoggerFactory
import org.springframework.boot.SpringApplication
import org.springframework.boot.context.event.ApplicationReadyEvent
import org.springframework.context.ApplicationContext
import org.springframework.context.event.EventListener
import org.springframework.stereotype.Component
import kotlin.system.exitProcess

/**
 * `--recommendation.import.discogs-path=<덤프>`로 기동하면 Discogs 덤프에서 카탈로그를 한 번 가져오고 종료한다 (ADR-0011).
 * `--recommendation.import.limit=N`이면 앞 N개 발매만 읽는다(빠른 확인 모드). 실패하면 종료 코드 1.
 * 웹 서버가 필요 없으면 `--spring.main.web-application-type=none`을 함께 준다.
 */
@Component
class CatalogImportRunner(
    private val importCatalog: ImportCatalogUseCase,
    private val properties: RecommendationProperties,
    private val context: ApplicationContext,
) {

    @EventListener(ApplicationReadyEvent::class)
    fun onReady() {
        val path = properties.import.discogsPath ?: return
        val succeeded = try {
            log.info("Discogs 가져오기 시작: {} (limit={})", path, properties.import.limit ?: "전체")
            val started = System.nanoTime()
            val report = importCatalog.execute(DiscogsDumpReader(path), properties.import.limit)
            log.info("Discogs 가져오기 완료 ({}초): {}", (System.nanoTime() - started) / 1_000_000_000, report)
            true
        } catch (e: Exception) {
            log.error("Discogs 가져오기 실패", e)
            false
        }
        exitProcess(SpringApplication.exit(context, { if (succeeded) 0 else 1 }))
    }

    private companion object {
        val log = LoggerFactory.getLogger(CatalogImportRunner::class.java)
    }
}
