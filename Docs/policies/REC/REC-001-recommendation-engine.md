# [REC-001] 자체 음악 추천 엔진 (백엔드 내장, 곡 메타데이터 기반)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | 날씨 추천(`GET /api/v1/curation/weather`), 시드 곡 디깅(`GET /api/v1/curation/similar`) | `Back` (`:domain` 추천 엔진, `:infrastructure` 카탈로그·표 어댑터) | 2026-10-26 |

---

## 1. 정책 개요
Last.fm 호출 결과가 불안정해서, 날씨 추천과 디깅 모두 **백엔드가 직접 만든 곡 카탈로그와 장르·무드 표로 추천을 계산**합니다. 오디오 분석은 하지 않고 **곡 메타데이터(장르·아티스트·발매일·차트 순위)** 만 씁니다. Last.fm은 폴백으로도 쓰지 않습니다.

---

## 2. 추천 알고리즘 상세 규칙

| 규격 ID | 규칙 항목 | 세부 로직 | 목적 |
| :--- | :--- | :--- | :--- |
| **[REC-001-A]** | **장르·무드 벡터 코사인 유사도** | 장르는 2단 분류(직접 정한 대분류 20개 안팎 + MusicBrainz 세부장르). 곡 장르 벡터는 세부장르 칸 **1.0**, 그 대분류 칸 **0.5**. 곡 무드 벡터는 대분류 무드 표 값의 평균이고, 무드가 이름에 드러나는 세부장르(dream pop, lo-fi 등)는 예외 표 값으로 덮어씀 | 장르가 엉뚱한 곡 방지, 같은 대분류끼리 부분 유사 |
| **[REC-001-B]** | **신선도 보정** | $$\text{FinalScore} = \text{Similarity} \times (1 - \lambda \times \text{NormalizedPopularity})$$ $\lambda = 0.35$. 인기도는 최근 12주 Apple 차트 순위 기록에서 계산한 0~1 값(최근 주 1.0, 주마다 ×0.85), 차트에 없던 곡은 0. Discogs로 들어온 곡은 **실린 발매 수**로 0~1 인기도를 정한다(`ln(1+n) / ln(1+최댓값)`). 차트 인기도가 있으면 둘 중 큰 값 | 같은 차트 상위곡만 나오는 문제 방지 |
| **[REC-001-C]** | **날씨 → 무드 규칙 표** | 날씨 상태(8종) 무드 + 기온 구간(5℃ 미만, 28℃ 이상) 무드 + 시간대 무드의 합. 시각은 서버 시간대 기준. 표는 데이터 파일이며 사용자가 검토함. **LLM은 기본값으로 쓰지 않음** (호출마다 결과가 달라지므로) | 같은 날씨·시간대에 일관된 분위기 |
| **[REC-001-D]** | **선택과 다양성** | 점수 0 초과 곡 중 상위 **100곡**에서 점수 비례 가중 무작위로 고른 뒤, **한 아티스트 최대 2곡**, 최대 **20곡**. 20곡이 안 되면 있는 만큼 응답, **0곡이면 실패** | 고정 카탈로그에서도 매번 같은 결과가 나오지 않게 |
| **[REC-001-E]** | **디깅 유사도** | 유사도 = 0.7 × 장르 벡터 코사인 + 0.3 × 무드 벡터 코사인. 시드 곡 자신은 제외. 장르 간 유사도 행렬(임베딩)은 2단계 과제 | 장르가 가까운 곡을 먼저 |
| **[REC-001-F]** | **디깅 시드 해석 순서** | ① 시드 곡명+아티스트의 정규화 키로 카탈로그 일치 곡의 장르 → ② 장르 직접 지정 표 → ③ MusicBrainz 곡(녹음) 장르 실시간 조회(**재시도 없이 한 번**) → ④ 그래도 장르가 없거나, 모든 후보의 유사도가 0이면 **실패**. 아티스트 장르는 쓰지 않음 | 앱 검색에서 온 카탈로그 밖 시드도 처리, MusicBrainz가 느려도 요청이 오래 걸리지 않게 |

수치(λ, 100, 2, 1.0/0.5, 0.7/0.3)는 모두 서버 설정값이며 위가 기본값입니다.

---

## 3. 카탈로그 규칙

| 항목 | 규칙 |
| :--- | :--- |
| **수집원** | **기본: Discogs 공식 데이터 덤프(`releases.xml.gz`, CC0, 매월 갱신)를 읽어 필요한 곡만 우리 카탈로그로 옮긴다.** 덤프 자체는 서버가 쓰지 않는다. 보조(수동 실행): Apple Music 차트 RSS(인기도용, 국가 기본 `us, gb, jp, kr`) + iTunes Search(시드 아티스트, 아티스트당 10곡) |
| **선택 기준** | **시드 아티스트(`seed-artists.json`)의 곡** 중 아래를 모두 통과한 곡. 아티스트당 상위 100곡(실린 발매 수 순). **발매 단위 제외**: ① 비공식 발매(부틀렉) ② 영상 전용 발매(DVD·Blu-ray·VHS 등만 든 발매, CD+DVD는 CD 곡 유지) ③ 비음악 발매(인터뷰·스포큰 워드·코미디·콘서트 영상·뮤직비디오) ④ 시험·홍보용 음반(테스트 프레싱, 화이트 라벨). **곡 단위 제외**: ⑤ 정식 유통 흔적이 없는 곡(대표 음반 묶음에 속한 발매에 한 번도 실리지 않았고 실린 발매가 1개뿐인 곡: 자체 발매 데모·초기곡) ⑥ 데모로만 존재하는 곡(모든 제목에 `demo` 꼬리) ⑦ 곡이 아닌 제목(`Bonus Tracks`·`Bonus Track for Japan` 같은 보너스 묶음·자리 표시, `Disc 1`·`Side A` 같은 디스크·면 머리, `Intro`·`Outro`·`Interlude`·`Skit`뿐인 트랙, 팬미팅·인터뷰·메이킹·코멘터리 같은 영상 부록 제목). 라이브·리믹스·리마스터는 제외하지 않는다. Discogs 동명이인 구분 번호(` (2)`)가 붙은 아티스트는 시드에 번호까지 적은 경우에만 채택한다. 기준은 교체 가능한 규칙으로 둔다 |
| **구성** | 시드 아티스트 약 800명 × 최대 100곡(약 7만 곡, 2026-10-26 전체 적재 실측 기준 상한 없이는 81만 곡이라 응답이 1.7~3초). **해외곡 70% 이상**은 시드 목록 비율로 보장. 국내곡이 부족해도 해외곡은 반드시 있어야 함. 넓힐 때는 시드 아티스트를 추가하거나 선택 기준을 더한다 |
| **장르** | 장르 직접 지정 표 → 없으면 **Discogs 장르+스타일**(소문자, 같은 곡이 여러 발매에 있으면 합집합) → (보조 수집으로 들어온 곡만) MusicBrainz 곡(녹음) 장르 → Apple 장르. **아티스트 장르는 쓰지 않음**(같은 아티스트라도 곡마다 장르가 다르므로). 세부장르의 대분류는 장르 분류 표(`genre-taxonomy.json`)의 수동 매핑으로 정함(MusicBrainz API는 장르 상하위 관계를 주지 않음, 2026-10-26 확인) |
| **장르 직접 지정** | `track-genres.json`에 `곡명\|아티스트` → 장르 목록을 적으면 다른 출처보다 우선하고, **카탈로그에 없는 곡이면 새 곡으로 추가**한다. 곡명 표기 차이(feat., 괄호, 대소문자)는 정규화 키([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md))로 맞춤. 다음 가져오기 또는 서버 재시작 때 반영 |
| **같은 곡 판정** | ISRC가 있으면 ISRC, 없으면 정규화 키 ([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md)). Discogs 곡은 정규화 키로 합치고 가장 이른 발매일을 남긴다. **표시 제목은 가장 깔끔한 제목**: 괄호·` - ` 꼬리가 없는 제목 → 더 많은 발매에 실린 제목 → 더 짧은 제목 순 |
| **수집 주기** | **Discogs 가져오기는 수동**(덤프가 갱신될 때 실행). 보조 수집도 수동이 기본이다: 기동 시 자동 수집(`on-startup`)과 주간 자동 수집(`cron`)은 **기본 꺼짐**이며 설정으로 켤 수 있다. 수집과 가져오기는 동시에 하나만 실행 |
| **빠른 확인 모드** | 가져오기는 덤프 앞 N개 발매만 읽는 옵션을 지원한다(전체 적재 전 동작 확인용) |
| **구조** | 가져오기 원본(덤프 형식), 선택 기준, 카탈로그 저장소는 각각 교체 가능한 구현체로 둔다. 추천 엔진과 가져오기 흐름은 특정 저장소·덤프 형식을 모른다 ([ADR-0011](../../adr/ADR-0011-discogs-dump-catalog-import.md)) |
| **수집 중 응답** | 기존 카탈로그로 응답. 수집이 끝나면 새 카탈로그로 한 번에 교체 |
| **부분 실패** | 수집원 하나가 실패해도 나머지 곡은 저장. 장르를 못 받은 곡은 다음 수집에서 다시 조회 |
| **외부 호출 제한** | MusicBrainz 초당 1회 + User-Agent 필수, iTunes 분당 약 20회 (보조 수집·디깅 시드 조회에만 해당) |
| **저장 금지** | Spotify 메타데이터는 카탈로그에 저장하지 않음(약관). 앨범 아트 보강은 응답 시점에만 ([WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md)). 오디오(미리듣기 음원)는 받지도 저장하지도 않음 |

---

## 4. 예외 및 연관 정책
- **카탈로그가 비어 있음**(첫 기동 직후 등): 추천은 실패하고 `TRACKS_UNAVAILABLE`(502)로 응답합니다. 대체 추천은 없습니다. ([WTR-007](../WTR/WTR-007-error-handling-no-fallback-curation.md), [COM-008](../COM/COM-008-bff-api-error-response.md))
- **디깅 시드 곡명·아티스트가 공백**: `INVALID_REQUEST`(400).
- **폴백 없음**: 추천 실패 시 Last.fm이나 다른 소스로 대체하지 않습니다. (이전 REC-001-D 1.5초 Last.fm 폴백은 폐기)
- **범위 밖**: 오디오 분석, 사용자 개인화(보관함 기반 선호 벡터), iOS 디깅 화면의 호출 전환(#7).
- **연관 정책 / 안건**:
  - [WTR-004: 날씨 무드 결정](../WTR/WTR-004-weather-to-mood-tag-random-mapping.md)
  - [WTR-005: BFF 단일 엔드포인트 수신](../WTR/WTR-005-track-fetch-and-metadata-enrichment.md)
  - [WTR-006: 서버 캐시 (날씨·디깅)](../WTR/WTR-006-cache-policy-and-no-auto-refresh.md)
  - [WTR-010: 추천 곡 식별자 규칙](../WTR/WTR-010-lastfm-track-normalization-and-identity.md)
  - [DIG-001: 시드 기반 연쇄 디깅](../DIG/DIG-001-seed-based-recursive-digging.md)
  - [ADR-0010: 백엔드 내장 메타데이터 추천 엔진](../../adr/ADR-0010-in-backend-metadata-recommendation-engine.md)
  - [ADR-0011: 카탈로그 초기 구축을 Discogs 덤프 일괄 적재로](../../adr/ADR-0011-discogs-dump-catalog-import.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 엔진: `Back/domain/.../recommendation/` (`TrackVectorizer`, `CatalogSnapshot`, `NoveltyDecayScoring`, `TrackSelector`, `CatalogWeatherRecommender`, `CatalogSimilarTrackRecommender`)
- 카탈로그: `Back/domain/.../catalog/` (`ImportCatalogUseCase`, `SeedArtistSelection`, `OfficialReleaseSelection`, `TrackTitleRules`, `CatalogSnapshotReloader`, `GenreOverrides`, 보조 수집 `RefreshCatalogUseCase`)
- 어댑터: `Back/infrastructure/.../discogs/DiscogsDumpReader.kt`, `catalog/SqliteTrackCatalog.kt`, `table/`, `apple/`, `musicbrainz/` / 조립: `Back/app/.../config/RecommendationConfiguration.kt`, `CatalogImportRunner.kt`
- 표 파일: `Back/app/src/main/resources/recommendation/genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`, `seed-artists.json`, `track-genres.json`

### 주요 값 및 원문 표현식
- `λ 0.35, 후보 100곡, 아티스트당 2곡, 결과 20곡, iTunes 아티스트당 10곡, 세부장르 1.0 / 대분류 0.5, 디깅 무드 가중 0.3, 인기도 12주·주당 ×0.85, 수집 7일, 차트 국가 us·gb·jp·kr, MusicBrainz 초당 1회`

### 검증 방법
- domain: `SparseVectorTests`, `TrackVectorizerTests`, `TrackSelectorTests`, `CatalogWeatherRecommenderTests`, `CatalogSimilarTrackRecommenderTests`, `ImportCatalogUseCaseTests`, `TrackTitleRulesTests`
- infrastructure: `DiscogsDumpReaderTests`, `SqliteTrackCatalogTests`, `TableAdaptersTests`, `FileGenreOverridesTests` / app: `RecommendationWiringTests`, `DefaultRecommenderWiringTests`
- 실측 (2026-10-26): Discogs 덤프 1,949만 발매 → 6.9만 곡, 서버 기동 10초, 캐시 미스 응답 0.8~1.8초(Spotify 보강 포함)

### 비고
- `무드 차원과 표 내용, 시드 아티스트 목록은 설계자 초안을 사용자가 검토한 뒤 확정`
- `장르가 빈 곡 찾기: sqlite3 ~/.musicsearch/catalog.db "SELECT title, artist FROM tracks WHERE genres_json = '[]'" → 결과를 track-genres.json에 "곡명|아티스트": [장르] 로 추가`

### 추천 흐름
```mermaid
flowchart LR
    W[날씨 + 시각] --> WM[무드 규칙 표<br/>REC-001-C]
    S[시드 곡] --> SR[시드 해석<br/>REC-001-F]
    WM --> SIM[카탈로그 곡과 코사인 유사도<br/>REC-001-A / E]
    SR --> SIM
    SIM --> SC[신선도 보정<br/>REC-001-B]
    SC --> SEL[상위 100곡 가중 무작위<br/>아티스트당 2곡 · 20곡<br/>REC-001-D]
```

### 변경 이력
- `2026-10-22 신설 (FastAPI 로컬 서버, Gemini 무드 증폭, 1.5초 Last.fm 폴백)`
- `2026-10-25 전면 개정: 백엔드(Kotlin) 내장 엔진, 곡 메타데이터만 사용, 날씨 무드는 규칙 표, Last.fm 폴백 폐기, 다양성 선택·시드 해석·카탈로그 규칙 추가 (ADR-0010, #14)`
- `2026-10-26 시뮬 확인(이미지 누락) 후속: 영상 전용·비음악·시험용 발매 제외, 정식 유통 흔적 없는 곡·데모 전용 곡 제외, 영상 부록 제목 제외, 표시 제목은 가장 깔끔한 제목 (계획 2026-10-26-sim-findings-refactor-plan.md)`
- `2026-10-26 곡이 아닌 제목(보너스 묶음, 디스크·면 머리, Intro·Outro·Interlude·Skit) 제외 (재적재 결과 6.9만 곡 중 478곡)`
- `2026-10-26 Discogs 선택 기준에 공식 발매만·아티스트당 상위 100곡(실린 발매 수 순) 추가, 실린 발매 수를 인기도로 (전체 적재 실측: 81만 곡 중 클래식 작곡가 37%, 응답 1.7~3초)`
- `2026-10-26 Discogs 동명이인: 구분 번호까지 비교, 번호가 붙은 아티스트는 시드에 번호를 적었을 때만 채택 (빠른 확인에서 Air (2)·Phoenix (8) 등 오탐 확인)`
- `2026-10-26 카탈로그 기본 수집원을 Discogs 덤프 일괄 적재(시드 아티스트 기준, 수동, 빠른 확인 모드)로 바꾸고 기존 API 수집은 보조·수동으로, 직접 지정 표로 새 곡 추가 허용 (ADR-0011)`
- `2026-10-26 초기 카탈로그를 약 5만 곡 → 약 8천 곡(iTunes 아티스트당 50곡 → 10곡)으로 줄임. 초기 적재 약 2일 → 약 10시간, 확인 뒤 확장`
- `2026-10-26 장르 출처에서 아티스트 장르 제거, 장르 직접 지정 표 추가, 대분류는 수동 매핑으로(MusicBrainz 상하위 관계 없음), 시드 해석을 곡 장르 실시간 조회(재시도 없음)로 (#14)`
- `2026-10-26 #14 전환 완료: 근거 코드·검증 칸을 실제 파일로, 전환 후 적용 비고 삭제`
</details>
