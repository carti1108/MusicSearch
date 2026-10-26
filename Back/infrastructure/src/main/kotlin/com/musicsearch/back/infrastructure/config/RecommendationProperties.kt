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
    val maxPerArtist: Int = 2,
    val randomize: Boolean = true,
    val subgenreWeight: Double = 1.0,
    val categoryWeight: Double = 0.5,
    val moodWeightInSimilarity: Double = 0.3,
    val refresh: Refresh = Refresh(),
    val import: Import = Import(),
    val apple: Apple = Apple(),
    val musicbrainz: MusicBrainz = MusicBrainz(),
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
     * 보조 수집(Apple 차트·iTunes·MusicBrainz). 기본은 수동이다 (REC-001, ADR-0011).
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

    /**
     * Discogs 덤프 가져오기 (ADR-0011). [discogsPath]를 주면 기동 후 한 번 가져오고 종료한다.
     *
     * @property discogsPath `discogs_YYYYMMDD_releases.xml.gz` (또는 `.xml`) 경로
     * @property limit 앞에서부터 읽을 발매 수(빠른 확인 모드). 없으면 끝까지
     * @property maxTracksPerArtist 아티스트당 남길 곡 수. 실린 발매 수가 많은 순 (REC-001)
     */
    class Import(
        val discogsPath: Path? = null,
        val limit: Int? = null,
        val maxTracksPerArtist: Int = 100,
    )

    class Apple(
        val rssBaseUrl: String = "https://rss.marketingtools.apple.com",
        val chartCountries: List<String> = listOf("us", "gb", "jp", "kr"),
        val chartSize: Int = 100,
        val itunesBaseUrl: String = "https://itunes.apple.com",
        val itunesCountry: String = "us",
        // 초기 적재 시간을 줄이려고 10곡으로 시작한다(약 10시간). 동작을 확인한 뒤 늘린다 (REC-001)
        val perArtist: Int = 10,
        val minInterval: Duration = Duration.ofSeconds(3),
    )

    /**
     * @property userAgent MusicBrainz 필수 헤더. 연락처는 저장소 주소
     * @property readTimeout MusicBrainz는 검색 응답이 3초(공통 타임아웃)를 넘기는 일이 잦아 따로 둔다 (2026-10-26 실측)
     */
    class MusicBrainz(
        val baseUrl: String = "https://musicbrainz.org",
        val userAgent: String = "MusicSearch/0.1 ( https://github.com/carti1108/MusicSearch )",
        // 정책은 초당 1회. 경계에 붙지 않게 여유를 둔다
        val minInterval: Duration = Duration.ofMillis(1100),
        val readTimeout: Duration = Duration.ofSeconds(10),
    )
}
