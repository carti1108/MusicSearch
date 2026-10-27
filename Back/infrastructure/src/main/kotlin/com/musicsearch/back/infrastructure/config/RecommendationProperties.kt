package com.musicsearch.back.infrastructure.config

import org.springframework.boot.context.properties.ConfigurationProperties
import java.nio.file.Path
import java.time.Duration

/**
 * 자체 추천 엔진 설정 (REC-001). 기본값이 정책 값이다. 숫자는 모두 여기서만 바꾼다.
 *
 * @property catalogPath SQLite 카탈로그 파일. 기본은 git 밖 사용자 폴더
 */
@ConfigurationProperties(prefix = "recommendation")
class RecommendationProperties(
    val catalogPath: Path = Path.of(System.getProperty("user.home"), ".musicsearch", "catalog.db"),
    val tables: Tables = Tables(),
    val lambda: Double = 0.35,
    val candidatePoolSize: Int = 100,
    val maxPerArtistInPool: Int = 5,
    val maxPerArtist: Int = 2,
    val randomize: Boolean = true,
    val subgenreWeight: Double = 1.0,
    val categoryWeight: Double = 0.5,
    val moodWeightInSimilarity: Double = 0.25,
    val relationWeightInSimilarity: Double = 0.20,
    val refresh: Refresh = Refresh(),
    val apple: Apple = Apple(),
) {
    /** 표 파일 위치. `classpath:` 또는 파일 경로 */
    class Tables(
        val taxonomy: String = "classpath:recommendation/genre-taxonomy.json",
        val mood: String = "classpath:recommendation/genre-mood.json",
        val weather: String = "classpath:recommendation/weather-mood.json",
        val seedArtists: String = "classpath:recommendation/seed-artists.json",
        val trackGenres: String = "classpath:recommendation/track-genres.json",
    )

    /**
     * 카탈로그 수집(Apple 차트·iTunes). 기본은 수동이다 (REC-001, ADR-0012).
     *
     * @property cron 주간 자동 수집 시각. 기본 `-`(꺼짐)
     * @property onStartup 기동 시 마지막 수집이 [maxAge]보다 오래됐으면 백그라운드로 수집. 기본 꺼짐
     * @property runOnce 기동 후 수집을 한 번 실행하고 종료
     */
    class Refresh(
        val maxAge: Duration = Duration.ofDays(7),
        val cron: String = "-",
        val onStartup: Boolean = false,
        val runOnce: Boolean = false,
    )

    class Apple(
        val rssBaseUrl: String = "https://rss.marketingtools.apple.com",
        val chartCountries: List<String> = listOf("us", "gb", "jp", "kr"),
        val chartSize: Int = 100,
        val itunesBaseUrl: String = "https://itunes.apple.com",
        // 카탈로그 밖 디깅 시드 장르 조회용 스토어. 수집은 가수 사전의 스토어를 쓴다
        val itunesCountry: String = "us",
        val perArtist: Int = 30,
        val minInterval: Duration = Duration.ofSeconds(3),
        // 차트 밖 곡 인기도: 가수별 검색 1위 → 마지막 곡 (REC-001-B)
        val rankPopularityTop: Double = 0.6,
        val rankPopularityBottom: Double = 0.1,
    )

}
