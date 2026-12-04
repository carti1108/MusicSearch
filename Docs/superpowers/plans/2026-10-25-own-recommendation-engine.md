# 자체 추천 엔진 (#14) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Last.fm 없이, 자체 카탈로그(곡 메타데이터)와 직접 만든 장르·무드 표로 날씨 추천과 시드 곡 디깅을 제공하는 추천 엔진을 `Back/`에 만든다.

**Architecture:** 추천 알고리즘(벡터화·유사도·점수·선택)은 `domain`의 순수 Kotlin이고, 모든 데이터(카탈로그 저장소, 표 파일, Apple·MusicBrainz)는 `domain` 포트 뒤 `infrastructure` 어댑터다. `app`이 설정값으로 구현체를 고른다. 카탈로그는 메모리 불변 스냅샷으로 올려 요청을 처리하고, 주간 수집이 끝나면 참조를 한 번에 교체한다.

**Tech Stack:** Kotlin 1.9.25, Spring Boot 3.4.13, JDK 21, JUnit 5 + kotlin.test, MockK, MockRestServiceServer, Redis(Testcontainers), SQLite(`org.xerial:sqlite-jdbc`, JDBC 직접 사용).

**Spec:** `Docs/superpowers/specs/2026-10-25-own-recommendation-engine-design.md`

## Global Constraints

- 모든 명령은 `Back/`에서 실행한다 (`./gradlew ...`). iOS 코드는 건드리지 않는다.
- 의존 방향: `api`, `infrastructure` → `domain`, `app` → 전부. `domain`은 Spring·Jackson·JDBC를 의존하지 않는다 (ADR-0002).
- 추천 알고리즘 클래스는 데이터 출처(SQLite, MusicBrainz, Apple, 파일)를 import하지 않는다. 데이터 어댑터는 점수·선택 로직을 import하지 않는다.
- 정책 변경이 코드보다 먼저다 (AGENTS.md §2). Task 0이 끝나기 전에 코드 작업을 시작하지 않는다.
- 값: λ = 0.35, 결과 20곡(`TRACK_LIMIT`), 후보 풀 100곡, 아티스트당 최대 2곡, 세부장르 칸 1.0 / 대분류 칸 0.5, 캐시 TTL 30분 / 보강 0곡 5분, Redis 타임아웃 0.5초, MusicBrainz 초당 1회 + User-Agent, 수집 주기 7일, 차트 국가 기본 `us, gb, jp, kr`, iTunes 기본 스토어 `us`, 카탈로그 목표 약 5만 곡·해외 70% 이상. 숫자는 전부 설정값(`recommendation.*`)이며 위가 기본값이다.
- 실패는 `SourceUnavailableException(SourceKind.TRACKS, source, reason)`으로 끝내고 캐시하지 않는다(WTR-007). 캐시는 fail-open(WTR-006).
- 표·목록(장르 분류, 무드 표, 날씨 규칙, 아티스트 시드)은 코드가 아니라 데이터 파일이다. 파일 경로는 설정값, 기본값은 classpath.
- 테스트 이름은 기존처럼 백틱 한국어 문장, 단언은 `kotlin.test`.
- 커밋 메시지는 `<type>: <한국어 설명>` 형식(기존 히스토리), 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. 시드 곡명 표기 차이: `Song (feat. X)`, `Song - Remastered 2011`, 대소문자·공백 차이가 같은 정규화 키가 되어야 한다 → Task 1 테스트.
2. 첫 기동 직후 카탈로그가 비어 있을 때 날씨·디깅 요청은 500이 아니라 `TRACKS_UNAVAILABLE`(502)이어야 한다 → Task 3, Task 13 테스트.
3. 시드 곡의 장르가 전부 미분류라 모든 유사도가 0이면, 무작위 20곡이 아니라 실패여야 한다 → Task 6 테스트.
4. 아티스트 상한 때문에 20곡을 못 채우면 있는 만큼 돌려주고(WTR-010), 0곡일 때만 실패한다 → Task 4 테스트.
5. 수집 중 소스 하나(MusicBrainz 503 등)가 실패해도 나머지 소스와 이미 받은 곡은 저장되고, 다음 실행에서 이어 받는다 → Task 8 테스트.

---

## 파일 구조

```
Back/domain/src/main/kotlin/com/musicsearch/back/domain/
  recommendation/
    SparseVector.kt              # 희소 벡터 + 코사인
    TrackKey.kt                  # 곡명+아티스트 정규화 키
    CatalogTrack.kt              # 카탈로그 곡 모델 (+ toTrack())
    GenreTaxonomy.kt             # 포트: 세부장르 → 대분류
    GenreMoodTable.kt            # 포트: 대분류/세부장르 → 무드 벡터
    TrackVectorizer.kt           # 곡 → 장르 벡터·무드 벡터
    CatalogSnapshot.kt           # 불변 스냅샷 (벡터 사전 계산, 인덱스)
    CatalogSnapshotHolder.kt     # 현재 스냅샷 보관·교체
    ScoringPolicy.kt             # 포트 + NoveltyDecayScoring
    TrackSelector.kt             # 상위 N 가중 무작위 + 아티스트 상한
    RecommendationSettings.kt    # 수치 설정 묶음
    WeatherMoodMapper.kt         # 포트: 날씨+시각 → 무드 벡터
    GenreSimilarity.kt           # 포트 + CosineGenreSimilarity
    CatalogWeatherRecommender.kt # TrackRecommender 구현 (날씨)
    SimilarTrackRecommender.kt   # 포트 (디깅)
    CatalogSimilarTrackRecommender.kt
    InvalidSeedException.kt
  catalog/
    TrackCatalog.kt              # 포트: 저장소
    TrackSource.kt               # 포트: 곡 수집원 + SourcedTrack, ChartEntry
    GenreSource.kt               # 포트: 곡·아티스트 장르, 장르 부모
    PopularityCalculator.kt
    RefreshCatalogUseCase.kt
  curation/
    CurationTtl.kt               # 기존 ttlFor 추출 (날씨·디깅 공용)
    SimilarTracksCache.kt        # 포트
    FindSimilarTracksUseCase.kt
    SimilarTracks.kt             # 결과 모델
Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/
  catalog/SqliteTrackCatalog.kt
  table/FileGenreTaxonomy.kt, FileGenreMoodTable.kt, RuleWeatherMoodMapper.kt, TableFiles.kt
  apple/AppleChartTrackSource.kt, ITunesArtistTrackSource.kt, (응답 DTO)
  musicbrainz/MusicBrainzGenreSource.kt, MusicBrainzRateLimiter.kt, (응답 DTO)
  cache/RedisJsonCache.kt, RedisSimilarTracksCache.kt, CachedSimilarTracksV1.kt
  config/RecommendationProperties.kt
Back/app/src/main/resources/recommendation/
  genre-taxonomy.json, genre-mood.json, weather-mood.json, seed-artists.json
Back/app/src/main/kotlin/com/musicsearch/back/config/
  RecommendationConfiguration.kt, CatalogRefreshScheduler.kt
Back/api/src/main/kotlin/com/musicsearch/back/api/curation/SimilarTracksController.kt
```

---

### Task 0: 브랜치, 정책·ADR 개정

**Files:**
- Modify: `Docs/policies/REC/REC-001-recommendation-engine.md`, `Docs/policies/WTR/WTR-004-*.md`, `WTR-005-*.md`, `WTR-006-*.md`, `WTR-010-*.md`, `Docs/policies/DIG/DIG-001-*.md`, 각 폴더 `README.md`, `Docs/policies/CHANGELOG.md`
- Create: `Docs/adr/ADR-0010-in-backend-metadata-recommendation-engine.md`
- Modify: `Docs/adr/ADR-0003-custom-recommendation-engine.md` (상태: Superseded by ADR-0010)

- [ ] **Step 1:** `main`에서 `feat/own-recommendation-engine` 브랜치를 만든다. 설계 문서와 이 계획 파일을 첫 커밋으로 넣는다.
- [ ] **Step 2:** `policy-manager` 스킬 절차로 개정한다. 내용은 스펙 그대로다.
  - REC-001: 백엔드 내장 엔진, 메타데이터 기반, 날씨→무드는 규칙 표, 폴백 없음(REC-001-D 폐기), 다양성 규칙(6.3), 시드 해석 순서(6.2).
  - WTR-004: 태그 무작위 매핑 → 무드 규칙 표.
  - WTR-005 / WTR-010: Last.fm 조회·정제 → 카탈로그 조회. WTR-010은 폐기하거나 카탈로그 식별자 규칙으로 개정.
  - WTR-006: 디깅 캐시 규칙(스펙 8.1) 추가.
  - DIG-001: 유사곡 출처를 백엔드 `GET /api/v1/curation/similar`로 개정(iOS 전환은 #7).
- [ ] **Step 3:** `adr-manager` 스킬로 ADR-0010를 쓰고 ADR-0003을 대체 처리한다. 대안(Python 별도 서버, 오디오 분석, Gemini 기본값)과 기각 이유를 스펙에서 옮긴다.
- [ ] **Step 4:** 커밋 `docs: 자체 추천 엔진 정책·ADR 개정 (REC-001, ADR-0010)`.

---

### Task 1: 희소 벡터와 곡 정규화 키

**Files:**
- Create: `domain/.../recommendation/SparseVector.kt`, `TrackKey.kt`
- Test: `domain/src/test/kotlin/com/musicsearch/back/domain/recommendation/SparseVectorTests.kt`, `TrackKeyTests.kt`

**Interfaces:**
- Produces:
  - `class SparseVector(weights: Map<String, Double>)`: `val weights`, `fun cosine(other: SparseVector): Double`(0 벡터가 끼면 0.0), `fun isZero(): Boolean`, `operator fun plus(other)`, `fun times(factor: Double)`, `companion val EMPTY`. 0 이하 가중치는 생성 시 버린다.
  - `object TrackKey { fun of(title: String, artist: String): String; fun ofArtist(artist: String): String }`

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `같은 방향 벡터의 코사인은 1이다`() =
    assertEquals(1.0, SparseVector(mapOf("a" to 1.0, "b" to 2.0)).cosine(SparseVector(mapOf("a" to 2.0, "b" to 4.0))), 1e-9)
@Test fun `겹치는 칸이 없으면 0이다`() =
    assertEquals(0.0, SparseVector(mapOf("a" to 1.0)).cosine(SparseVector(mapOf("b" to 1.0))))
@Test fun `0 벡터와의 코사인은 NaN이 아니라 0이다`() =
    assertEquals(0.0, SparseVector.EMPTY.cosine(SparseVector(mapOf("a" to 1.0))))

@Test fun `feat 괄호 리마스터 표기와 대소문자 공백을 무시한다`() {
    val expected = TrackKey.of("Get Lucky", "Daft Punk")
    assertEquals(expected, TrackKey.of("Get Lucky (feat. Pharrell Williams)", "Daft Punk"))
    assertEquals(expected, TrackKey.of("Get Lucky - Remastered 2013", " DAFT  PUNK "))
    assertEquals(expected, TrackKey.of("Get Lucky [Radio Edit]", "daft punk"))
}
@Test fun `한글은 그대로 두고 공백만 정리한다`() =
    assertEquals(TrackKey.of("밤편지", "아이유"), TrackKey.of(" 밤편지 ", "아이유"))
@Test fun `아티스트의 feat 표기도 제거한다`() =
    assertEquals(TrackKey.ofArtist("Daft Punk"), TrackKey.ofArtist("Daft Punk feat. Pharrell Williams"))
```

- [ ] **Step 2:** `./gradlew :domain:test --tests '*SparseVectorTests' --tests '*TrackKeyTests'` → 컴파일 실패.
- [ ] **Step 3:** 구현. 정규화 순서: 소문자(Locale.ROOT) → `(...)`, `[...]` 제거 → ` - ` 이후 제거 → `feat.`/`ft.`/`featuring` 이후 제거 → 영문자·숫자·한글 외 문자를 공백으로 → 공백 압축·trim. 키는 `"$title|$artist"`.
- [ ] **Step 4:** 같은 명령 → PASS.
- [ ] **Step 5:** 커밋 `feat: 추천 엔진 희소 벡터와 곡 정규화 키`.

---

### Task 2: 카탈로그 곡 모델과 벡터화

**Files:**
- Create: `domain/.../recommendation/CatalogTrack.kt`, `GenreTaxonomy.kt`, `GenreMoodTable.kt`, `TrackVectorizer.kt`, `RecommendationSettings.kt`
- Test: `domain/src/test/.../recommendation/TrackVectorizerTests.kt`

**Interfaces:**
- Consumes: `SparseVector`, `TrackKey` (Task 1)
- Produces:
  - `data class CatalogTrack(val id: String, val title: String, val artist: String, val isrc: String?, val mbid: String?, val releaseDate: String?, val genres: Set<String>, val popularity: Double)` — `popularity` 0~1. `val key = TrackKey.of(title, artist)`, `val artistKey = TrackKey.ofArtist(artist)`. `fun toTrack(): Track` (`imageUrl = null`, 나머지 매핑).
  - `interface GenreTaxonomy { fun categoryOf(genre: String): String? }`
  - `interface GenreMoodTable { fun moodOfCategory(category: String): SparseVector; fun moodOverride(genre: String): SparseVector? }`
  - `data class RecommendationSettings(val lambda: Double = 0.35, val candidatePoolSize: Int = 100, val maxPerArtist: Int = 2, val randomize: Boolean = true, val subgenreWeight: Double = 1.0, val categoryWeight: Double = 0.5, val moodWeightInSimilarity: Double = 0.3)`
  - `class TrackVectorizer(taxonomy: GenreTaxonomy, moodTable: GenreMoodTable, settings: RecommendationSettings)`: `fun genreVector(genres: Set<String>): SparseVector`, `fun moodVector(genres: Set<String>): SparseVector`
- 장르 문자열은 소문자 trim으로 비교한다. 대분류 칸 키는 `"cat:$category"`로 세부장르 칸과 섞이지 않게 한다.

- [ ] **Step 1: 실패하는 테스트** (가짜 taxonomy: `dream pop`·`shoegaze` → `indie`, `hip hop` → `hiphop`)

```kotlin
@Test fun `세부장르 칸 1과 대분류 칸 0점5를 함께 넣는다`() =
    assertEquals(mapOf("dream pop" to 1.0, "cat:indie" to 0.5), vectorizer.genreVector(setOf("Dream Pop")).weights)
@Test fun `대분류가 같은 장르끼리는 부분 유사하다`() {
    val sim = vectorizer.genreVector(setOf("dream pop")).cosine(vectorizer.genreVector(setOf("shoegaze")))
    assertEquals(0.2, sim, 1e-9) // 0.25 / (1.25)
}
@Test fun `대분류를 모르는 장르는 세부장르 칸만 갖는다`() =
    assertEquals(mapOf("vaporwave" to 1.0), vectorizer.genreVector(setOf("vaporwave")).weights)
@Test fun `무드는 대분류 무드의 평균이고 세부장르 예외가 있으면 그것으로 덮어쓴다`() {
    // indie 무드 {calm:0.6, bright:0.4}, dream pop 예외 {dreamy:1.0}
    assertEquals(mapOf("dreamy" to 1.0), vectorizer.moodVector(setOf("dream pop")).weights)
    assertEquals(mapOf("calm" to 0.6, "bright" to 0.4), vectorizer.moodVector(setOf("shoegaze")).weights)
}
@Test fun `장르가 없으면 빈 벡터다`() = assertTrue(vectorizer.moodVector(emptySet()).isZero())
```

- [ ] **Step 2:** `./gradlew :domain:test --tests '*TrackVectorizerTests'` → FAIL.
- [ ] **Step 3:** 구현. 무드 = (예외가 있는 장르는 예외 벡터, 없는 장르는 대분류 무드)를 더한 뒤 장르 수로 나눈 평균.
- [ ] **Step 4:** PASS 확인.
- [ ] **Step 5:** 커밋 `feat: 카탈로그 곡 모델과 장르·무드 벡터화`.

---

### Task 3: 카탈로그 스냅샷과 교체

**Files:**
- Create: `domain/.../recommendation/CatalogSnapshot.kt`, `CatalogSnapshotHolder.kt`
- Test: `domain/src/test/.../recommendation/CatalogSnapshotTests.kt`

**Interfaces:**
- Consumes: `CatalogTrack`, `TrackVectorizer`
- Produces:
  - `class CatalogSnapshot(tracks: List<CatalogTrack>, vectorizer: TrackVectorizer)`: `val entries: List<Entry>`(`data class Entry(val track: CatalogTrack, val genreVector: SparseVector, val moodVector: SparseVector)`), `fun findByKey(key: String): Entry?`, `fun findByArtistKey(artistKey: String): List<Entry>`, `val isEmpty`. 생성 시 벡터를 한 번만 계산한다.
  - `class CatalogSnapshotHolder(initial: CatalogSnapshot)`: `fun current(): CatalogSnapshot`(비어 있으면 `SourceUnavailableException(TRACKS, "catalog", "카탈로그 비어 있음")`), `fun replace(next: CatalogSnapshot)`. 내부는 `AtomicReference`.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `비어 있는 스냅샷이면 current는 TRACKS 소스 실패를 던진다`() {
    val e = assertFailsWith<SourceUnavailableException> { CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer)).current() }
    assertEquals(SourceKind.TRACKS, e.kind)
}
@Test fun `교체 전에 꺼낸 스냅샷은 교체 후에도 그대로다`() {
    val holder = CatalogSnapshotHolder(snapshotOf(track("A")))
    val before = holder.current()
    holder.replace(snapshotOf(track("B")))
    assertEquals(listOf("A"), before.entries.map { it.track.title })
    assertEquals(listOf("B"), holder.current().entries.map { it.track.title })
}
@Test fun `정규화 키와 아티스트 키로 찾는다`() {
    val s = snapshotOf(track("Get Lucky", artist = "Daft Punk"), track("One More Time", artist = "Daft Punk"))
    assertNotNull(s.findByKey(TrackKey.of("get lucky (feat. x)", "DAFT PUNK")))
    assertEquals(2, s.findByArtistKey(TrackKey.ofArtist("daft punk")).size)
}
```

- [ ] **Step 2–4:** `./gradlew :domain:test --tests '*CatalogSnapshotTests'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: 카탈로그 메모리 스냅샷과 원자적 교체`.

---

### Task 4: 점수와 선택

**Files:**
- Create: `domain/.../recommendation/ScoringPolicy.kt`, `TrackSelector.kt`
- Test: `ScoringPolicyTests.kt`, `TrackSelectorTests.kt`

**Interfaces:**
- Produces:
  - `fun interface ScoringPolicy { fun score(similarity: Double, popularity: Double): Double }`, `class NoveltyDecayScoring(private val lambda: Double) : ScoringPolicy` → `similarity * (1 - lambda * popularity)`
  - `data class Scored(val track: CatalogTrack, val score: Double)`
  - `class TrackSelector(settings: RecommendationSettings, random: kotlin.random.Random)`: `fun select(candidates: List<Scored>, limit: Int, exclude: Set<String> = emptySet()): List<CatalogTrack>` (`exclude`는 곡 id)

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `인기도 1인 곡은 점수가 0점35만큼 깎인다`() =
    assertEquals(0.65, NoveltyDecayScoring(0.35).score(1.0, 1.0), 1e-9)

@Test fun `점수 0 이하 후보는 고르지 않는다`()          // 전부 0점이면 빈 목록
@Test fun `한 아티스트는 최대 2곡이다`()                 // 같은 아티스트 5곡 + 다른 아티스트 1곡, limit 20 → 3곡
@Test fun `후보가 모자라면 있는 만큼만 돌려준다`()        // 후보 3곡 → 3곡, 예외 없음
@Test fun `exclude에 든 곡은 빠진다`()
@Test fun `randomize false면 점수 내림차순 상위 limit곡이다`()
@Test fun `randomize true면 상위 100곡 밖의 곡은 절대 뽑히지 않는다`() // 150곡, Random(42), 1000회 반복
@Test fun `같은 시드의 Random이면 같은 결과다`()
```

- [ ] **Step 2:** `./gradlew :domain:test --tests '*ScoringPolicyTests' --tests '*TrackSelectorTests'` → FAIL.
- [ ] **Step 3:** 구현. 선택 알고리즘:
  1. 점수 > 0, exclude 아님 → 점수 내림차순 → 상위 `candidatePoolSize`.
  2. `randomize`면 점수를 가중치로 비복원 가중 추출(Efraimidis–Spirakis: key = `random.nextDouble().pow(1/score)`, key 내림차순), 아니면 점수순.
  3. 그 순서대로 훑으며 아티스트 키별 `maxPerArtist`를 넘는 곡은 건너뛰고 `limit`곡에서 멈춘다.
- [ ] **Step 4:** PASS 확인.
- [ ] **Step 5:** 커밋 `feat: 신선도 감쇄 점수와 다양성 선택`.

---

### Task 5: 날씨 추천 엔진

**Files:**
- Create: `domain/.../recommendation/WeatherMoodMapper.kt`, `CatalogWeatherRecommender.kt`
- Test: `CatalogWeatherRecommenderTests.kt`

**Interfaces:**
- Consumes: `TrackRecommender`(기존), `CatalogSnapshotHolder`, `ScoringPolicy`, `TrackSelector`
- Produces:
  - `fun interface WeatherMoodMapper { fun moodOf(weather: Weather, localTime: java.time.LocalTime): SparseVector }`
  - `class CatalogWeatherRecommender(snapshots: CatalogSnapshotHolder, moodMapper: WeatherMoodMapper, scoring: ScoringPolicy, selector: TrackSelector, clock: java.time.Clock) : TrackRecommender`
- 시각은 `LocalTime.now(clock)`. 서버 시간대 기준(스펙에 위치별 시간대 없음, 개인 머신 전제).

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `날씨 무드와 곡 무드의 코사인에 인기도 감쇄를 곱해 고른다`()
    // 비 → {calm:1}; 곡 A {calm} pop 0.0, 곡 B {calm} pop 1.0, 곡 C {energetic} → randomize=false, 결과 [A, B]
@Test fun `고정 Clock의 시각을 무드 매퍼에 넘긴다`()        // Clock.fixed(…T22:00) → 매퍼가 22:00을 받음
@Test fun `맞는 곡이 하나도 없으면 TRACKS 소스 실패다`()    // 날씨 무드와 겹치는 무드가 없는 카탈로그
@Test fun `날씨 무드가 빈 벡터면 TRACKS 소스 실패다`()
@Test fun `결과는 CatalogTrack toTrack으로 바뀐 Track이다`()
```

- [ ] **Step 2–4:** `./gradlew :domain:test --tests '*CatalogWeatherRecommenderTests'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: 카탈로그 기반 날씨 추천 엔진`.

---

### Task 6: 디깅 추천 엔진과 시드 해석

**Files:**
- Create: `domain/.../catalog/GenreSource.kt`, `domain/.../recommendation/GenreSimilarity.kt`, `SimilarTrackRecommender.kt`, `CatalogSimilarTrackRecommender.kt`, `InvalidSeedException.kt`
- Test: `CatalogSimilarTrackRecommenderTests.kt`

**Interfaces:**
- Produces:
  - `interface GenreSource { fun recordingGenres(isrc: String?, title: String, artist: String): Set<String>; fun artistGenres(artist: String): Set<String>; fun parentGenres(genre: String): Set<String> }` — 빈 집합 = 정보 없음. 호출 실패는 `SourceUnavailableException(TRACKS, ...)`.
  - `fun interface GenreSimilarity { fun similarity(a: SparseVector, b: SparseVector): Double }`, `object CosineGenreSimilarity : GenreSimilarity`
  - `interface SimilarTrackRecommender { fun recommend(title: String, artist: String, limit: Int): List<Track> }`
  - `class CatalogSimilarTrackRecommender(snapshots: CatalogSnapshotHolder, vectorizer: TrackVectorizer, genreSource: GenreSource, genreSimilarity: GenreSimilarity, scoring: ScoringPolicy, selector: TrackSelector, settings: RecommendationSettings) : SimilarTrackRecommender`
  - `class InvalidSeedException(message: String) : RuntimeException(message)` — 곡명이나 아티스트가 공백
- 유사도 = `(1 - w) * genreSimilarity(genreVec) + w * mood cosine`, `w = settings.moodWeightInSimilarity`.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `카탈로그에 시드가 있으면 그 곡의 장르로 찾고 시드 자신은 뺀다`()
@Test fun `시드가 없으면 같은 아티스트 곡들의 장르 합집합을 쓴다`()      // GenreSource 호출 0회
@Test fun `아티스트도 없으면 GenreSource 아티스트 장르를 쓴다`()          // 가짜 GenreSource 호출 1회
@Test fun `어디에도 장르가 없으면 TRACKS 소스 실패다`()
@Test fun `시드 장르가 전부 미분류라 모든 유사도가 0이면 TRACKS 소스 실패다`() // Review Focus 3
@Test fun `곡명이나 아티스트가 공백이면 InvalidSeedException이다`()
@Test fun `GenreSource가 실패하면 그 예외가 그대로 나간다`()
```

- [ ] **Step 2–4:** `./gradlew :domain:test --tests '*CatalogSimilarTrackRecommenderTests'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: 시드 곡 기반 디깅 추천 엔진`.

---

### Task 7: 디깅 유스케이스와 캐시 포트

**Files:**
- Create: `domain/.../curation/CurationTtl.kt`, `SimilarTracksCache.kt`, `SimilarTracks.kt`, `FindSimilarTracksUseCase.kt`
- Modify: `domain/.../curation/CurateMusicForWeatherUseCase.kt` (private `ttlFor`와 TTL 상수를 `CurationTtl`로 이동, 동작 동일)
- Test: `FindSimilarTracksUseCaseTests.kt`; 기존 `CurateMusicForWeatherUseCaseTests`는 그대로 통과해야 함

**Interfaces:**
- Produces:
  - `object CurationTtl { val DEFAULT: Duration /*30분*/; val DEGRADED: Duration /*5분*/; fun of(recommended: List<Track>, enriched: List<Track>): Duration }`
  - `data class SimilarTracks(val seedTitle: String, val seedArtist: String, val tracks: List<Track>)`
  - `interface SimilarTracksCache { fun get(seedKey: String): SimilarTracks?; fun put(seedKey: String, result: SimilarTracks, ttl: Duration) }` — fail-open 약속은 `CurationCache`와 같은 KDoc.
  - `class FindSimilarTracksUseCase(recommender: SimilarTrackRecommender, enricher: TrackMetadataEnricher, cache: SimilarTracksCache)`: `fun execute(title: String, artist: String): SimilarTracks`. 캐시 키 `TrackKey.of(title, artist)`. 20곡. 기존 상수 `CurateMusicForWeatherUseCase.TRACK_LIMIT`를 쓴다.

- [ ] **Step 1: 실패하는 테스트** (기존 `CurateMusicForWeatherUseCaseTests`의 가짜 클래스 스타일을 따름)

```kotlin
@Test fun `캐시에 없으면 20곡을 추천받아 보강하고 정규화 키로 30분 저장한다`()
@Test fun `표기만 다른 같은 시드는 같은 캐시를 탄다`()       // "Get Lucky (feat. X)" 저장 → "get lucky" 조회 Hit
@Test fun `보강이 한 곡도 안 되면 5분 저장한다`()
@Test fun `추천이 실패하면 저장하지 않고 예외를 그대로 던진다`()
```

- [ ] **Step 2–4:** `./gradlew :domain:test --tests '*FindSimilarTracksUseCaseTests' --tests '*CurateMusicForWeatherUseCaseTests'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: 디깅 유스케이스와 캐시 포트`.

---

### Task 8: 카탈로그 수집 유스케이스

**Files:**
- Create: `domain/.../catalog/TrackCatalog.kt`, `TrackSource.kt`, `PopularityCalculator.kt`, `RefreshCatalogUseCase.kt`
- Test: `PopularityCalculatorTests.kt`, `RefreshCatalogUseCaseTests.kt`

**Interfaces:**
- Produces:
  - `data class ChartEntry(val country: String, val rank: Int)`
  - `data class SourcedTrack(val title: String, val artist: String, val isrc: String?, val releaseDate: String?, val sourceGenres: Set<String>, val chart: ChartEntry?)`
  - `interface TrackSource { val name: String; fun fetch(): List<SourcedTrack> }`
  - `data class ChartRank(val trackId: String, val country: String, val week: LocalDate, val rank: Int)`
  - `interface TrackCatalog { fun loadAll(): List<CatalogTrack>; fun upsert(tracks: List<CatalogTrack>); fun recordRanks(ranks: List<ChartRank>); fun ranksSince(week: LocalDate): List<ChartRank>; fun tracksWithoutGenres(limit: Int): List<CatalogTrack>; fun updateGenres(trackId: String, genres: Set<String>); fun genreParents(): Map<String, Set<String>>; fun saveGenreParents(genre: String, parents: Set<String>); fun lastRefreshedAt(): Instant?; fun markRefreshed(at: Instant) }`
- 장르 부모 관계는 **수집 시에만** 외부(`GenreSource.parentGenres`)에서 받아 카탈로그에 저장한다. 처음 보는 장르만 조회한다. 스냅샷을 만들거나 추천할 때는 네트워크를 쓰지 않는다(Task 10의 `parentLookup`은 저장된 맵을 읽는다).
  - `object PopularityCalculator { fun calculate(ranks: List<ChartRank>, today: LocalDate, weeks: Int = 12): Map<String, Double> }` — 곡별 Σ (1 − (rank−1)/maxRank) × 최근 주일수록 큰 가중치(최근 주 1.0, 주마다 ×0.85)를 최댓값으로 나눠 0~1. 순위 기록 없는 곡은 맵에 없음(=0).
  - `class RefreshCatalogUseCase(sources: List<TrackSource>, genreSource: GenreSource, catalog: TrackCatalog, snapshots: CatalogSnapshotHolder, vectorizer: TrackVectorizer, clock: Clock)`: `fun execute(): RefreshReport`, `fun isStale(maxAge: Duration): Boolean`, `data class RefreshReport(val added: Int, val updated: Int, val genresFilled: Int, val failedSources: List<String>)`
- 곡 id: ISRC가 있으면 `"isrc:$isrc"`, 없으면 `"key:" + TrackKey.of(...)`. 같은 키면 병합(ISRC·장르는 비어 있는 쪽을 채움).
- 장르 채우기 순서: `recordingGenres` → 비면 `artistGenres` → 비면 `sourceGenres`. 한 곡의 `GenreSource` 실패는 그 곡만 건너뛴다(장르 없음으로 남아 다음 실행에서 `tracksWithoutGenres`로 재시도).

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `최근 주 1위는 1점이고 순위 기록이 없으면 맵에 없다`()
@Test fun `오래된 주의 순위일수록 작게 반영된다`()
@Test fun `ISRC가 같은 곡은 소스가 달라도 하나로 합친다`()
@Test fun `ISRC가 없으면 정규화 키로 합친다`()
@Test fun `곡 장르가 없으면 아티스트 장르 그다음 소스 장르를 쓴다`()
@Test fun `소스 하나가 실패해도 다른 소스 곡은 저장되고 failedSources에 이름이 남는다`()  // Review Focus 5
@Test fun `한 곡의 장르 조회가 실패해도 나머지는 진행되고 그 곡은 다음 실행에서 다시 조회된다`()
@Test fun `처음 보는 장르만 부모를 조회해 저장한다`()          // 이미 genreParents에 있는 장르는 조회 0회
@Test fun `끝나면 차트 순위를 기록하고 인기도를 갱신하고 스냅샷을 교체하고 markRefreshed한다`()
@Test fun `마지막 수집이 7일보다 오래됐거나 기록이 없으면 isStale이다`()
```

- [ ] **Step 2–4:** `./gradlew :domain:test --tests '*PopularityCalculatorTests' --tests '*RefreshCatalogUseCaseTests'` FAIL → 구현 → PASS. 가짜 `TrackCatalog`는 테스트 파일 안 인메모리 구현.
- [ ] **Step 5:** 커밋 `feat: 카탈로그 수집 유스케이스와 인기도 계산`.

---

### Task 9: SQLite 카탈로그 저장소

**Files:**
- Modify: `infrastructure/build.gradle.kts` (`implementation("org.xerial:sqlite-jdbc:3.46.1.3")`, BOM 미관리라 버전 명시)
- Create: `infrastructure/.../catalog/SqliteTrackCatalog.kt`
- Test: `infrastructure/src/test/.../catalog/SqliteTrackCatalogTests.kt` (`@TempDir`)

**Interfaces:**
- Consumes: `TrackCatalog` (Task 8)
- Produces: `class SqliteTrackCatalog(dbPath: java.nio.file.Path) : TrackCatalog` — Spring 어노테이션 없음(조립은 Task 13). 생성 시 상위 폴더 생성, 스키마 `CREATE TABLE IF NOT EXISTS`: `tracks(id PK, title, artist, isrc, mbid, release_date, genres_json, popularity)`, `chart_ranks(track_id, country, week, rank, PK(track_id,country,week))`, `genre_parents(genre PK, parents_json)`, `meta(key PK, value)`. `java.sql.DriverManager`로 직접 연결, `upsert`·`recordRanks`는 트랜잭션 하나.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `upsert한 곡을 loadAll로 그대로 읽는다`()             // 장르 집합, null 필드 포함
@Test fun `같은 id를 다시 upsert하면 덮어쓴다`()
@Test fun `장르가 빈 곡만 tracksWithoutGenres로 나온다`()
@Test fun `같은 곡 같은 국가 같은 주의 순위는 한 번만 저장된다`()
@Test fun `ranksSince는 그 주 이후만 준다`()
@Test fun `markRefreshed 값은 새 인스턴스에서도 읽힌다`()       // 같은 파일로 재생성
@Test fun `없는 폴더 경로도 만들어서 연다`()
@Test fun `저장한 장르 부모 관계를 genreParents로 읽는다`()
```

- [ ] **Step 2–4:** `./gradlew :infrastructure:test --tests '*SqliteTrackCatalogTests'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: SQLite 카탈로그 저장소`.

---

### Task 10: 표 파일 어댑터 (장르 분류·무드·날씨 규칙)

**Files:**
- Create: `infrastructure/.../table/TableFiles.kt`, `FileGenreTaxonomy.kt`, `FileGenreMoodTable.kt`, `RuleWeatherMoodMapper.kt`
- Create (빈 형식 예시만, 내용은 Task 15): `app/src/main/resources/recommendation/genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`
- Test: `infrastructure/src/test/.../table/*Tests.kt` + `infrastructure/src/test/resources/recommendation-fixtures/*.json`

**Interfaces:**
- Consumes: `GenreTaxonomy`, `GenreMoodTable`, `WeatherMoodMapper`. `parentLookup`은 조립 시 `TrackCatalog.genreParents()`(Task 8) 맵 조회로 연결한다(네트워크 없음).
- Produces:
  - `object TableFiles { fun <T> read(location: String, type: Class<T>, objectMapper: ObjectMapper): T }` — `classpath:` 또는 파일 경로. 읽기 실패·형식 오류는 기동 실패(`IllegalStateException`, 파일 위치 포함).
  - `genre-taxonomy.json`: `{"categories": ["ballad", ...], "genreToCategory": {"dream pop": "indie", "K-Pop": "kpop-dance", ...}}`
  - `class FileGenreTaxonomy(table, parentLookup: (String) -> Set<String>, maxDepth: Int = 5) : GenreTaxonomy` — 표에 있으면 바로, 없으면 부모를 너비 우선으로 `maxDepth`까지 올라가 표에 있는 첫 장르의 대분류. 찾은 대분류만 메모리 캐시한다. 미분류는 캐시하지 않는다(수집으로 부모 관계가 늘면 다음 스냅샷에서 다시 풀리도록). 부모 조회 실패는 미분류로 처리(예외 전파 안 함).
  - `genre-mood.json`: `{"moods": ["calm", ...], "categories": {"ballad": {"calm": 0.8, "sad": 0.6}}, "overrides": {"lo-fi": {"calm": 1.0}}}` — 로드 시 `moods` 밖 키, `categories` 밖 대분류가 있으면 기동 실패.
  - `weather-mood.json`: `{"conditions": {"RAIN": {...}}, "temperature": [{"below": 5, "mood": {...}}, {"atLeast": 28, "mood": {...}}], "timeOfDay": [{"from": "22:00", "to": "05:00", "mood": {...}}]}` — `RuleWeatherMoodMapper.moodOf` = 상태 무드 + 해당 기온 구간 무드 + 해당 시간대 무드의 합. 자정을 넘는 구간 지원. `WeatherCondition` 8종 키가 모두 있어야 기동 성공.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `표에 있는 장르는 바로 대분류를 준다`()
@Test fun `표에 없는 장르는 부모를 따라 올라가 대분류를 찾는다`()   // "nu-gaze" → "shoegaze" → indie
@Test fun `부모 조회가 실패하거나 깊이 5를 넘으면 미분류다`()
@Test fun `순환하는 부모 관계에서도 끝난다`()
@Test fun `정의 안 된 무드 키가 있으면 로드에 실패한다`()
@Test fun `비 22시 3도면 상태 기온 시간대 무드를 더한다`()
@Test fun `22시부터 5시 구간은 새벽 2시에도 적용된다`()
@Test fun `날씨 상태 8종 중 하나라도 없으면 로드에 실패한다`()
```

- [ ] **Step 2–4:** `./gradlew :infrastructure:test --tests 'com.musicsearch.back.infrastructure.table.*'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: 장르 분류·무드·날씨 규칙 표 파일 어댑터`.

---

### Task 11: Apple 수집원 (차트 RSS, iTunes Search)

**Files:**
- Create: `infrastructure/.../apple/AppleChartTrackSource.kt`, `ITunesArtistTrackSource.kt`, `AppleResponses.kt`
- Create: `app/src/main/resources/recommendation/seed-artists.json` (형식 `{"artists": ["Daft Punk", ...]}`, 내용은 Task 15)
- Test: `AppleChartTrackSourceTests.kt`, `ITunesArtistTrackSourceTests.kt` (MockRestServiceServer, 실제 응답 일부를 픽스처로)

**Interfaces:**
- Consumes: `TrackSource`, `SourcedTrack`, `ChartEntry`
- Produces:
  - `class AppleChartTrackSource(restClientBuilder, baseUrl: String, countries: List<String>, size: Int) : TrackSource` — `GET {baseUrl}/api/v2/{country}/music/most-played/{size}/songs.json`. `results[].name/artistName/releaseDate/genres[].name` → `SourcedTrack(chart = ChartEntry(country, index+1))`, ISRC 없음. 국가 하나 실패 시 그 국가만 건너뛰고 경고 로그, 전 국가 실패면 `SourceUnavailableException(TRACKS, "apple-chart", …)`.
  - `class ITunesArtistTrackSource(restClientBuilder, baseUrl: String, country: String, artists: List<String>, perArtist: Int, minInterval: Duration) : TrackSource` — `GET {baseUrl}/search?term={artist}&entity=song&limit={perArtist}&country={country}`. `artistName`이 시드와 `TrackKey.ofArtist` 기준으로 같은 결과만 채택. 호출 간 `minInterval`(기본 3초, 분당 20회) 대기. `primaryGenreName` → `sourceGenres`. 아티스트 하나 실패는 건너뜀.
- 기본값(Task 13 설정): RSS base `https://rss.marketingtools.apple.com`, size 100, iTunes base `https://itunes.apple.com`, perArtist 50.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `국가별 차트 순위를 ChartEntry로 담는다`()
@Test fun `한 국가가 503이어도 나머지 국가 곡은 돌려준다`()
@Test fun `모든 국가가 실패하면 TRACKS 소스 실패다`()
@Test fun `iTunes 결과 중 시드 아티스트가 아닌 곡은 버린다`()
@Test fun `iTunes 요청에 country와 entity song을 보낸다`()
```

- [ ] **Step 2–4:** `./gradlew :infrastructure:test --tests 'com.musicsearch.back.infrastructure.apple.*'` FAIL → 구현 → PASS. 테스트에서는 `minInterval = Duration.ZERO`.
- [ ] **Step 5:** 커밋 `feat: Apple 차트·iTunes 곡 수집원`.

---

### Task 12: MusicBrainz 장르 소스

**Files:**
- Create: `infrastructure/.../musicbrainz/MusicBrainzGenreSource.kt`, `MusicBrainzRateLimiter.kt`, `MusicBrainzResponses.kt`
- Test: `MusicBrainzGenreSourceTests.kt`, `MusicBrainzRateLimiterTests.kt`

**Interfaces:**
- Consumes: `GenreSource` (Task 6)
- Produces:
  - `class MusicBrainzRateLimiter(minInterval: Duration, clock: Clock, sleeper: (Duration) -> Unit)`: `fun <T> call(block: () -> T): T` — 스레드 안전, 직전 호출로부터 `minInterval`(기본 1초) 보장.
  - `class MusicBrainzGenreSource(restClientBuilder, baseUrl: String, userAgent: String, limiter: MusicBrainzRateLimiter) : GenreSource`
    - `recordingGenres`: ISRC가 있으면 `GET /ws/2/isrc/{isrc}?inc=genres&fmt=json`, 없으면 `GET /ws/2/recording?query=recording:"{title}" AND artist:"{artist}"&limit=1&fmt=json` 후 `GET /ws/2/recording/{mbid}?inc=genres&fmt=json`. 장르 이름 소문자.
    - `artistGenres`: `GET /ws/2/artist?query=artist:"{artist}"&limit=1&fmt=json` → `GET /ws/2/artist/{mbid}?inc=genres&fmt=json`
    - `parentGenres`: 장르 간 "subgenre of" 관계 조회. **구현 전 확인**: MusicBrainz WS/2가 장르 관계를 주는 경로(예: `/ws/2/genre/{mbid}?inc=genre-rels`)를 실제 호출로 확인하고, 없으면 빈 집합을 돌려주고 KDoc에 사유를 적는다(이 경우 미분류 장르는 Task 15의 수동 매핑으로만 처리).
    - 모든 요청에 `User-Agent` 헤더. 503은 limiter 간격을 두고 최대 2회 재시도 후 `SourceUnavailableException(TRACKS, "musicbrainz", "HTTP 503")`. 404·검색 결과 0건은 빈 집합.

- [ ] **Step 1: 실패하는 테스트**

```kotlin
@Test fun `연속 호출 사이에 최소 1초를 기다린다`()              // 가짜 clock·sleeper로 대기 시간 기록
@Test fun `모든 요청에 User-Agent를 보낸다`()
@Test fun `ISRC가 있으면 ISRC 조회로 장르를 가져온다`()
@Test fun `검색 결과가 없으면 빈 집합이다`()
@Test fun `503이면 두 번 재시도한 뒤 TRACKS 소스 실패다`()
```

- [ ] **Step 2–4:** `./gradlew :infrastructure:test --tests 'com.musicsearch.back.infrastructure.musicbrainz.*'` FAIL → 구현 → PASS.
- [ ] **Step 5:** 커밋 `feat: MusicBrainz 장르 소스와 호출 제한`.

---

### Task 13: 디깅 Redis 캐시, API, 조립

**Files:**
- Create: `infrastructure/.../cache/RedisJsonCache.kt` (기존 `RedisCurationCache`의 get/put fail-open 로직 추출), `RedisSimilarTracksCache.kt`, `CachedSimilarTracksV1.kt`
- Modify: `infrastructure/.../cache/RedisCurationCache.kt` (헬퍼 사용, 키·동작 동일)
- Create: `infrastructure/.../config/RecommendationProperties.kt`
- Create: `api/.../curation/SimilarTracksController.kt`; Modify: `api/.../curation/WeatherCurationResponse.kt` (`Track.toResponse()`를 `internal`로 열어 재사용), `api/.../error/ApiExceptionHandler.kt` (`InvalidSeedException` → `INVALID_REQUEST`)
- Create: `app/.../config/RecommendationConfiguration.kt`, `app/.../config/CatalogRefreshScheduler.kt`
- Modify: `app/.../config/CurationConfiguration.kt` (`FindSimilarTracksUseCase` 빈), `app/src/main/resources/application.yml`, `app/src/test/resources/application-test.yml`
- Test: `infrastructure/.../cache/RedisSimilarTracksCacheTests.kt`, `api/.../curation/SimilarTracksApiTests.kt`, `app/.../config/RecommendationWiringTests.kt`, 기존 `RedisCurationCacheTests`·`CurationCacheIntegrationTests`·`RedisFailOpenTests` 통과 유지

**Interfaces:**
- Consumes: Task 3–12 전부
- Produces:
  - Redis 키 `curation:similar:v1:{seedKey}`, 값 `CachedSimilarTracksV1(seedTitle, seedArtist, tracks: List<CachedTrack>)`(`CachedCurationV2.CachedTrack` 재사용).
  - `GET /api/v1/curation/similar?title=&artist=` → `SimilarTracksResponse(seed: SeedResponse(title, artist), tracks: List<TrackResponse>)`. 파라미터 누락은 기존 `INVALID_REQUEST`, 공백은 `InvalidSeedException` → `INVALID_REQUEST`, `SourceUnavailableException(TRACKS)` → `TRACKS_UNAVAILABLE`.
  - `@ConfigurationProperties("recommendation") class RecommendationProperties`: `catalogPath: Path`(기본 `${user.home}/.musicsearch/catalog.db`), `tables.{taxonomy,mood,weather,seedArtists}`(기본 `classpath:recommendation/*.json`), `lambda`, `candidatePoolSize`, `maxPerArtist`, `randomize`, `subgenreWeight`, `categoryWeight`, `moodWeightInSimilarity`, `refresh.{maxAge=7d, cron="0 0 4 * * MON", onStartup=true}`, `apple.{rssBaseUrl, chartCountries=[us,gb,jp,kr], chartSize=100, itunesBaseUrl, itunesCountry=us, perArtist=50, minInterval=3s}`, `musicbrainz.{baseUrl=https://musicbrainz.org, userAgent, minInterval=1s}`.
  - `curation.recommender: catalog`이면 `CatalogWeatherRecommender`가 `TrackRecommender`로 주입된다(`@ConditionalOnProperty(havingValue = "catalog")`). 이 Task에서는 기본값을 아직 `lastfm`으로 둔다.
  - `CatalogRefreshScheduler`: `@EnableScheduling`, cron에 `RefreshCatalogUseCase.execute()`. `ApplicationReadyEvent`에서 `onStartup && isStale(maxAge)`면 별도 스레드로 실행(기동을 막지 않음). 동시 실행 방지(`AtomicBoolean`). 수동 실행: `--recommendation.refresh.run-once=true`로 기동하면 한 번 실행 후 종료.
  - 시작 시 `SqliteTrackCatalog.loadAll()`로 첫 스냅샷을 만든다(비어 있어도 기동 성공).

- [ ] **Step 1: 실패하는 테스트**

```kotlin
// RedisSimilarTracksCacheTests (기존 RedisCurationCacheTests 방식)
@Test fun `저장한 결과를 같은 키로 읽는다`()
@Test fun `Redis 예외면 조회는 null이고 저장은 무시한다`()
// SimilarTracksApiTests (기존 WeatherCurationApiTests 방식)
@Test fun `title과 artist로 시드와 곡 목록을 돌려준다`()
@Test fun `artist가 없으면 400 INVALID_REQUEST다`()
@Test fun `공백 title이면 400 INVALID_REQUEST다`()
@Test fun `카탈로그가 비어 있으면 502 TRACKS_UNAVAILABLE이다`()       // Review Focus 2
// RecommendationWiringTests (@SpringBootTest, @TempDir 카탈로그 경로, refresh.on-startup=false)
@Test fun `curation recommender가 catalog면 CatalogWeatherRecommender가 주입된다`()
@Test fun `SimilarTrackRecommender와 RefreshCatalogUseCase가 빈으로 등록된다`()
@Test fun `표 파일이 형식에 맞지 않으면 기동에 실패한다`()
```

- [ ] **Step 2:** `./gradlew :infrastructure:test --tests '*RedisSimilarTracksCacheTests' :api:test --tests '*SimilarTracksApiTests' :app:test --tests '*RecommendationWiringTests'` → FAIL.
- [ ] **Step 3:** 구현.
- [ ] **Step 4:** 위 명령 + `./gradlew :infrastructure:test --tests '*RedisCurationCacheTests' :app:test --tests '*CurationCacheIntegrationTests' --tests '*RedisFailOpenTests'` → PASS (Testcontainers는 Docker 필요).
- [ ] **Step 5:** 커밋 `feat: 디깅 API·캐시와 추천 엔진 조립`.

---

### Task 14: 수집 통합 확인 (실제 외부 호출, 소량)

**Files:** 없음(코드 변경이 생기면 해당 Task 범위로 수정)

- [ ] **Step 1:** `seed-artists.json`을 임시로 3명, `chartSize`를 10, `chartCountries`를 `us`로 줄여 `./gradlew :app:bootRun --args='--recommendation.refresh.run-once=true --recommendation.catalog-path=<scratch>/catalog.db'` 실행. 기대: `RefreshReport` 로그에 added > 0, failedSources 비어 있음.
- [ ] **Step 2:** 같은 DB로 서버를 띄워(`curation.recommender=catalog`) `curl 'localhost:8080/api/v1/curation/similar?title=<수집된 곡>&artist=<아티스트>'`와 날씨 API를 호출. 기대: 200, 곡 목록, 같은 아티스트 2곡 이하.
- [ ] **Step 3:** MusicBrainz `parentGenres` 확인 결과(Task 12)를 사용자에게 보고한다. 임시 변경은 되돌린다.

---

### Task 15: 표·목록 초안과 사용자 검토 (게이트)

**Files:**
- Modify: `app/src/main/resources/recommendation/genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`, `seed-artists.json`
- Create: `Docs/superpowers/specs/2026-10-25-recommendation-tables-review.md` (표를 사람이 읽기 좋게 펼친 검토용 문서)

- [ ] **Step 1:** 초안 작성.
  - 대분류 20개 안팎(스펙 5절 예시 기반 + 해외 중심 보강: pop, rock, indie, hiphop, rnb, electronic, dance, jazz, classical, folk-acoustic, metal, soul-funk, latin, country, ballad, kpop-dance, jpop, ost, ambient, lofi 등).
  - 무드 8개 안팎(예: calm, bright, energetic, sad, dreamy, warm, dark, romantic). 대분류 × 무드 표.
  - 세부장르 예외 표(lo-fi, dream pop, shoegaze, chillwave, sad 계열 등).
  - Apple 장르명(`K-Pop`, `Pop`, `Hip-Hop/Rap`, `R&B/Soul`, `Alternative`, `Dance`, `Electronic`, `Singer/Songwriter`, `Soundtrack`, `J-Pop` 등) → 대분류 매핑을 `genreToCategory`에 포함.
  - 날씨 8종 + 기온 구간(5℃ 미만, 28℃ 이상) + 시간대(새벽·아침·노을·밤) 규칙.
  - 시드 아티스트 약 1,000명. 해외 70% 이상, 대분류별로 고르게.
- [ ] **Step 2:** `./gradlew :app:test --tests '*RecommendationWiringTests'` → 실제 파일로 기동 PASS(형식 검증).
- [ ] **Step 3:** 커밋 `feat: 추천 표·시드 아티스트 초안`.
- [ ] **Step 4:** **사용자 검토를 받는다.** 검토 문서를 링크하고 수정 요청을 반영한다. 승인 전에는 Task 16으로 넘어가지 않는다.
- [ ] **Step 5:** 사용자가 초기 적재를 실행한다(최소 14시간, 중단 후 재실행하면 이어서 진행): `./gradlew :app:bootRun --args='--recommendation.refresh.run-once=true'`. 적재 후 장르 빈도 상위 300개 중 대분류에 닿지 않은 장르를 SQLite에서 뽑아 `genreToCategory`에 보충하고 다시 사용자 확인을 받는다.

---

### Task 16: 전환과 Last.fm 제거

**Files:**
- Modify: `app/src/main/resources/application.yml` (`curation.recommender: catalog`, `lastfm:` 블록 삭제), `app/src/test/resources/application-test.yml` (`lastfm` 삭제, `curation.recommender: catalog`, 카탈로그 경로는 테스트 임시 경로)
- Modify: `infrastructure/.../config/ExternalApiProperties.kt` (`LastFmProperties` 삭제)
- Delete: `infrastructure/.../lastfm/*` (main·test), `app/src/test/.../infrastructure/lastfm/TrackRecommenderWiringTests.kt`
- Modify: `app/src/test/.../infrastructure/config/ExternalApiPropertiesTests.kt` (Last.fm 항목 제거), `Back/README.md`·`.env.example`(있으면)에서 `LASTFM_API_KEY` 제거
- Modify: `CatalogWeatherRecommender`의 `@ConditionalOnProperty`를 `matchIfMissing = true`로

- [ ] **Step 1:** `RecommendationWiringTests`에 `설정이 없어도 CatalogWeatherRecommender가 주입된다` 추가 → FAIL 확인.
- [ ] **Step 2:** 위 파일 변경.
- [ ] **Step 3:** `grep -ri "lastfm\|last\.fm\|audioscrobbler" Back --include=*.kt --include=*.yml --include=*.kts --include=*.md` → 정책 문서 링크 외 결과 없음.
- [ ] **Step 4:** 전체 테스트 `./gradlew test` → PASS (마지막에 한 번).
- [ ] **Step 5:** 커밋 `refactor: 날씨 추천을 자체 엔진으로 전환하고 Last.fm 제거`.
- [ ] **Step 6:** `gh issue edit 14`로 본문을 스펙 기준(Kotlin 내장, 메타데이터, Last.fm 제거)으로 갱신하고, #7에 "iOS 디깅은 `GET /api/v1/curation/similar` 호출, 폴백 없음" 코멘트를 남긴다. 둘 다 사용자 확인 후 실행.
