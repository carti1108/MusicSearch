# 자체 추천 DB 구축 계획: Discogs 덤프 일괄 적재 & 커스텀 카탈로그 전환 (#14)

> **For Claude / Agentic Workers:**
> 이 문서는 기존 `2026-10-25-own-recommendation-engine.md`의 **Task 15(초기 적재 1.5~2일 대기)** 문제를 해결하기 위해 사용자가 결정한 **새 데이터 적재 및 운영 계획**입니다.
> 새 세션에서는 이 문서를 기준으로 정책 갱신 → Discogs 로컬 덤프 적재기 구현 → `catalog.db` 적재 → Task 16(Last.fm 제거 및 전환) 순서로 진행합니다.

---

## 1. 배경 및 사용자 결정 사항

### 왜 바꾸는가?
- 기존 계획은 iTunes Search + MusicBrainz API(초당 1회 제한)를 순차 호출해 초기 적재에 **약 1.5~2일(또는 축소 시 8~10시간)** 이 걸렸다.
- 또한 MusicBrainz는 유저 투표 태그 방식이라 장르가 비어 있는 곡이 많았다.

### 새로운 방향 **[사용자 결정]**
1. **우리만의 로컬 카탈로그 DB(`catalog.db`)를 중심으로 운영한다.**
2. **초기 데이터는 Discogs 공식 공개 데이터(`CC0` Public Domain, 저작권 제약 없음)를 받아 우리 DB에 일괄 적재(Bulk Import / 복붙)한다.**
   - Discogs의 `Genre`(대분류)와 `Style`(세부장르: `Synth-pop`, `Dream Pop`, `Shoegaze`, `City Pop`, `Lo-Fi` 등)을 그대로 우리 DB의 `genres`에 넣는다.
   - API 초당 1회 제한을 기다리지 않고 로컬 파싱으로 **수 분 내에** 초기 카탈로그 적재를 끝낸다.
   - **메모리 크기는 신경 쓰지 않는다.** 카탈로그 곡 수가 많아져도 그대로 메모리 스냅샷에 올려 처리한다.
3. **기존 `seed-artists.json`(822명) + Discogs 유명 음반 자동 추출을 합쳐서(하이브리드) 적재한다. [결정]**
   - **시드 아티스트 보장**: `seed-artists.json`에 있는 아티스트(한국·일본·해외 핵심 가수 822명)의 정식 음반 곡들은 `master_id` 유무와 관계없이 **무조건 포함**한다 (LP/실물 재발매가 적어 마스터가 없는 최신 K-pop·인디·J-pop 누락 방지).
   - **유명 음반 자동 확장**: `seed-artists.json`에 없는 가수라도, Discogs에서 여러 판본이 묶인 정식 대표 음반(`<master_id is_main_release="true">`)은 **자동으로 함께 적재**해 글로벌 카탈로그 폭을 넓힌다.
4. **한 번 채운 우리 DB는 직접 커스텀하며 키운다.**
   - **`track-genres.json` 하나로 곡 추가 + 장르 수정 모두 지원 [결정]**:
     - `track-genres.json`에 `"곡명|아티스트": ["장르1", "장르2"]`를 적으면, 이미 `catalog.db`에 있는 곡은 장르를 덮어쓰고, **`catalog.db`에 아직 없는 곡이면 새 곡(`CatalogTrack`)으로 스냅샷에 자동 추가**한다.
     - 즉, DB 툴을 열지 않고 `track-genres.json` 파일에 한 줄 적는 것만으로 새 아티스트·곡 추가와 장르 지정이 동시에 끝난다.
   - 대량 추가나 직접 편집이 필요할 때는 SQLite GUI(DB Browser for SQLite, IntelliJ Database 탭)로 `catalog.db`를 직접 수정하거나 `seed-artists.json`에 가수를 추가한다.
   - 장르 대분류 매핑(`genre-taxonomy.json`), 무드 점수(`genre-mood.json`), 날씨 규칙(`weather-mood.json`)도 데이터 파일로 계속 다듬는다.
   - 주간 자동 수집(MusicBrainz 장시간 폴링)은 기본 비활성화(`on-startup: false`, `cron: "-"`)하거나, 필요할 때만 수동/차트 갱신으로 돌린다.
5. **이미 구현된 추천 엔진 코드는 그대로 유지한다.**
   - `:domain`의 추천 계산(`CatalogWeatherRecommender`, `CatalogSimilarTrackRecommender`, `CatalogSnapshot`, `TrackVectorizer`, `NoveltyDecayScoring`, `TrackSelector`), `:infrastructure`의 `SqliteTrackCatalog`, Redis 캐시, Spotify 보강 코드는 **수정 없이 그대로 재사용**한다.

---

## 2. Discogs 데이터 구조와 적재 설계

### 2.1 Discogs XML 덤프 스키마 핵심
- 공식 배포처: `https://data.discogs.com/` (매월 1일 갱신, `CC0` 라이선스)
- 파일 종류:
  - `discogs_YYYYMMDD_releases.xml.gz`: 개별 음반과 **수록곡 목록(`<tracklist>`)**, `<genres>`, `<styles>`, `<artists>`, `<released>`, `<master_id is_main_release="true">` 포함.
  - *(참고: `masters.xml.gz`에는 앨범 제목·장르·스타일만 있고 `<tracklist>` 수록곡 제목이 없다. 따라서 곡 단위 적재에는 `releases.xml.gz` 스트리밍 파싱 또는 아래 하이브리드 방식을 쓴다.)*

### 2.2 적재 설계 (`DiscogsDumpImporter` — 하이브리드 채택 규칙)

메모리 크기는 신경 쓰지 않아도 되므로, 빠르고 직관적으로 파싱해 우리 DB(`catalog.db`)에 대량 적재한다.

1. **채택 규칙 (시드 아티스트 보장 + 유명 마스터 음반 합치기)**:
   - `<release status="Accepted">` 인 정식 릴리스만 대상.
   - 다음 **두 조건 중 하나라도 만족하면** 해당 음반의 수록곡을 적재한다:
     - **조건 A (시드 아티스트 보장)**: 음반 아티스트(정규화 아티스트 키 `TrackKey.ofArtist`)가 `seed-artists.json` 목록에 포함된 경우 (`master_id` 유무와 무관하게 채택하여 한국·일본·핵심 아티스트 곡 보장, 리마스터 중복은 `TrackKey` 병합으로 자동 통합).
     - **조건 B (유명 음반 자동 포함)**: `seed-artists.json`에 없더라도, `<master_id is_main_release="true">` 속성을 가진 정식 마스터 메인 릴리스인 경우 (전 세계 유명 음반 자동 확보 및 무명 단발성 희귀반/재발매 중복 제외).
2. **필드 변환 규칙**:
   - **아티스트명 정리**: Discogs는 동명이인을 구분하려고 `"Taylor Swift (2)"`, `"IU (3)"`처럼 뒤에 숫자를 붙인다. 정규식 `\s+\(\d+\)$`와 끝의 `*`(ANV 표시)를 제거해 순수 아티스트명으로 정규화한다. `Various` (컴필레이션) 아티스트는 트랙별 `<artists>`가 있으면 그것을 쓰고, 없으면 건너뛴다.
   - **곡(Track) 추출**: `<tracklist><track>` 중 `<type_>`이 `"heading"`/`"index"`가 아니고 `<title>`이 비어 있지 않은 실제 곡만 추출한다.
   - **장르(`genres`)**: `<genres><genre>` + `<styles><style>`을 모두 소문자(`lowercase(Locale.ROOT)`)로 변환해 합집합으로 넣는다.
     - 예: `<genre>Electronic</genre>`, `<style>Synth-pop</style>`, `<style>Dream Pop</style>` → `genres = ["dream pop", "electronic", "synth-pop"]`
   - **ID 및 중복 병합**:
     - `key = TrackKey.of(title, artist)` → `id = "key:$key"`
     - 같은 `id`가 여러 번 나오면 장르 집합을 합치고(`genres union`), 가장 빠른 발매일(`releaseDate`)을 유지한다.
   - **저장**: `SqliteTrackCatalog.upsert(batch)`로 1,000곡 단위 배치 트랜잭션 저장 후 `catalog.markRefreshed(now)`.

### 2.3 `genre-taxonomy.json`에 Discogs Genre/Style 매핑 보강
- Discogs의 15개 기본 `Genre`(`rock`, `electronic`, `pop`, `hip hop`, `jazz`, `funk / soul`, `classical`, `folk, world, & country`, `latin`, `reggae`, `blues`, `stage & screen` 등)와 주요 `Style`(`city pop`, `synth-pop`, `dream pop`, `shoegaze`, `lo-fi`, `bossa nova`, `ambient`, `k-pop`, `j-pop`, `ballad`, `neo soul`, `boom bap`, `house`, `techno`, `indie rock` 등)이 우리 21개 대분류에 빠짐없이 매핑되도록 `genre-taxonomy.json`을 보강한다.

---

## 3. 단계별 실행 계획 (Claude 작업 순서)

### Task A: 정책(SSOT) 및 ADR 갱신 (`policy-manager` 절차)
코드 변경 전에 `Docs/policies/`와 `Docs/adr/`를 먼저 갱신하고 사용자 확인을 받는다(AGENTS.md §2).

- **수정 파일**:
  - `Docs/policies/REC/REC-001-recommendation-engine.md`, `Docs/policies/REC/README.md`
  - `Docs/adr/ADR-0010-in-backend-metadata-recommendation-engine.md`
  - `Docs/policies/CHANGELOG.md`
- **변경 내용**:
  - 카탈로그 초기 구축 출처에 **Discogs 공식 데이터 덤프(`CC0`) 일괄 적재 및 자체 카탈로그 DB 커스텀 운영**을 명시.
  - 디깅 시드 해석 순서(REC-001-F): ① 우리 카탈로그(`catalog.db`) 일치 곡 장르 → ② 직접 지정 표(`track-genres.json`) → ③ (선택) MusicBrainz 실시간 조회 → ④ 실패.
  - 서버 기동 시 자동 외부 수집(`recommendation.refresh.on-startup`) 기본값을 `false`로 두어, 우리가 구축·커스텀한 `catalog.db`가 기동 시 바로 스냅샷으로 올라오게 함.

---

### Task B: Discogs 덤프 임포터 구현 (`:infrastructure`, `:app`)

- **Create**:
  - `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/discogs/DiscogsDumpImporter.kt`
    - 입력: `dumpPath: Path` (`.xml` 또는 `.xml.gz`), `catalog: TrackCatalog`, `seedArtists: Set<String>` (`seed-artists.json`에서 읽은 정규화 아티스트 키 집합)
    - 채택 조건: `TrackKey.ofArtist(artist) in seedArtists` (시드 아티스트는 무조건 채택) **또는** `<master_id is_main_release="true">` (시드 밖 유명 마스터 메인 릴리스 자동 채택)
    - XML 파싱 → 아티스트명 숫자 접미어(` (2)`) 제거 → `genres` + `styles` 소문자 추출 → `CatalogTrack` 변환(같은 `TrackKey`는 장르 합집합으로 병합) → 배치 `catalog.upsert`
  - `Back/infrastructure/src/test/kotlin/com/musicsearch/back/infrastructure/discogs/DiscogsDumpImporterTests.kt`
    - 샘플 Discogs XML 픽스처(시드 아티스트 곡은 `master_id` 없어도 채택, 비시드 아티스트는 `is_main_release="true"`만 채택, `Artist (2)` 숫자 접미어 제거, `genres`+`styles` 병합, 헤더 트랙 제외, `.xml.gz` 압축 읽기)를 `@TempDir` SQLite DB에 적재하는 단위 테스트 작성
- **Modify**:
  - `Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/GenreOverrides.kt` & `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/table/FileGenreOverrides.kt`
    - `track-genres.json`에 적힌 `"곡명|아티스트": ["장르1", "장르2"]` 항목이 기존 카탈로그(`catalog.loadAll()`)에 있으면 장르를 덮어쓰고, **카탈로그에 없는 곡이면 `CatalogTrack(id = "key:${TrackKey.of(title, artist)}", title = title.trim(), artist = artist.trim(), isrc = null, mbid = null, releaseDate = null, genres = normalizedGenres, popularity = 0.0)`으로 스냅샷에 자동 추가**하는 `GenreOverrides.applyToAll(tracks: List<CatalogTrack>): List<CatalogTrack>` 확장 함수 추가 (`RecommendationConfiguration.catalogSnapshotHolder`와 `RefreshCatalogUseCase.replaceSnapshot`에서 사용, 단위 테스트 추가).
  - `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/config/RecommendationProperties.kt`
    - `recommendation.import.discogs-path: Path? = null` 추가
    - `recommendation.refresh.on-startup` 기본값을 `false`로 변경 (이미 적재된 로컬 DB 사용 우선)
  - `Back/app/src/main/kotlin/com/musicsearch/back/config/CatalogRefreshScheduler.kt` (또는 별도 `CatalogImportRunner`)
    - `--recommendation.import.discogs-path=/path/to/discogs_releases.xml.gz` 인자가 주어지면 기동 시 `DiscogsDumpImporter`를 실행해 `catalog.db`를 채우고 스냅샷을 갱신한 뒤 종료(`exitProcess(0)`).
  - `Back/app/src/main/resources/recommendation/genre-taxonomy.json`
    - Discogs 기본 Genre/Style 이름(`funk / soul`, `folk, world, & country`, `stage & screen`, `hip-hop`, `synth-pop` 등)이 모두 대분류에 매핑되도록 추가.

- **검증 명령**:
  ```bash
  cd Back
  export JAVA_HOME=~/.jdks/corretto-21.0.12.1
  ./gradlew :domain:test --tests '*GenreOverrides*' :infrastructure:test --tests 'com.musicsearch.back.infrastructure.discogs.*' --tests '*FileGenreOverrides*' :app:test --tests '*RecommendationWiringTests'
  ```

---

### Task C: 초기 카탈로그 DB(`catalog.db`) 적재 및 커스텀 검증

사용자와 함께 아래 둘 중 편한 파일로 `catalog.db` 적재를 실행한다(소요 시간: 수 초 ~ 수 분):

1. **방법 1 (Discogs 공식 덤프 파일 사용)**:
   - `https://data.discogs.com/`에서 최신 `discogs_YYYYMMDD_releases.xml.gz`(또는 `masters` 변환본) 다운로드
   - 실행:
     ```bash
     cd Back
     export JAVA_HOME=~/.jdks/corretto-21.0.12.1
     ./gradlew :app:bootRun --args='--recommendation.import.discogs-path=/경로/discogs_releases.xml.gz --spring.main.web-application-type=none'
     ```
2. **방법 2 (대용량 덤프 다운로드 전 즉시 테스트용 시드 DB 생성)**:
   - 당장 수 GB 덤프를 받기 전에도 서버와 추천을 바로 돌려볼 수 있도록, Discogs 포맷의 엄선된 시드 카탈로그 데이터(JSON/XML 또는 스크립트)로 `catalog.db`를 몇 초 만에 생성하고, 이후 언제든 위 명령으로 확장할 수 있게 한다.
3. **적재 후 확인**:
   - `sqlite3 ~/.musicsearch/catalog.db "SELECT count(*) FROM tracks;"`
   - 상위 장르 중 `genre-taxonomy.json`에 매핑되지 않은 장르가 있으면 보충.

---

### Task D: 자체 엔진 전환 및 Last.fm 완전 제거 (기존 Task 16)

`catalog.db` 적재와 표 확인이 끝나면 기존 계획의 Task 16을 수행한다.

1. `application.yml`, `application-test.yml`:
   - `curation.recommender: catalog`를 기본값으로 설정 (`CatalogWeatherRecommender`의 `@ConditionalOnProperty`에 `matchIfMissing = true`)
   - `lastfm:` 설정 블록 및 `LASTFM_API_KEY` 제거
2. Last.fm 코드 삭제:
   - `Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/lastfm/` 전체 삭제
   - `Back/infrastructure/src/test/kotlin/com/musicsearch/back/infrastructure/lastfm/` 및 `TrackRecommenderWiringTests.kt` 삭제
   - `ExternalApiProperties.kt` 및 테스트에서 `LastFmProperties` 제거
3. 정책 문서 마무리:
   - `COM-008`: `INVALID_REQUEST` 원인에 디깅 시드 누락·공백·200자 초과 반영
   - `REC-001`, `WTR-004/005/006/010`, `DIG-001`: "구현 중" 표기를 실제 구현 파일·테스트 경로로 갱신하고 "전환 후 적용" 비고 제거
4. 전체 테스트 1회 실행:
   ```bash
   cd Back
   export JAVA_HOME=~/.jdks/corretto-21.0.12.1
   ./gradlew test
   ```

---

## 4. 우리가 카탈로그를 커스텀하는 방법 (운영 치트시트)

적재가 끝난 뒤 우리가 원하는 대로 DB와 추천을 다듬는 방법입니다:

| 하고 싶은 일 | 수정할 곳 | 반영 시점 |
| :--- | :--- | :--- |
| **새 곡·아티스트 간단 추가 또는 기존 곡 장르 수정** | `Back/app/src/main/resources/recommendation/track-genres.json`에 `"곡명\|아티스트": ["dream pop", "indie"]` 추가 (DB에 없으면 새 곡으로 자동 추가, 있으면 장르 덮어쓰기) | 서버 재시작 시 스냅샷에 즉시 반영 |
| **DB(`catalog.db`) 직접 편집·대량 추가** | DB Browser for SQLite / IntelliJ Database 탭에서 `tracks` 테이블 직접 수정 또는 추가 덤프 임포트 | 서버 재시작 시 반영 |
| **세부장르가 속한 대분류 변경** | `Back/app/src/main/resources/recommendation/genre-taxonomy.json` 수정 | 서버 재시작 시 반영 |
| **장르별 무드 점수(차분·신남 등) 조정** | `Back/app/src/main/resources/recommendation/genre-mood.json` 수정 | 서버 재시작 시 반영 |
| **날씨·기온·시간대별 무드 조정** | `Back/app/src/main/resources/recommendation/weather-mood.json` 수정 | 서버 재시작 시 반영 |
