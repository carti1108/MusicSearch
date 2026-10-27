# [REC-001] 자체 음악 추천 엔진 (백엔드 내장, 곡 메타데이터 기반)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | 날씨 추천(`GET /api/v1/curation/weather`), 시드 곡 디깅(`GET /api/v1/curation/similar`) | `Back` (`:domain` 추천 엔진, `:infrastructure` 카탈로그·표 어댑터) | 2026-10-27 |

---

## 1. 정책 개요
Last.fm 호출 결과가 불안정해서, 날씨 추천과 디깅 모두 **백엔드가 직접 만든 곡 카탈로그와 장르·무드 표로 추천을 계산**합니다. 오디오 분석은 하지 않고 **곡 메타데이터(장르·아티스트·발매일·차트 순위)** 만 씁니다. Last.fm은 폴백으로도 쓰지 않습니다.

---

## 2. 추천 알고리즘 상세 규칙

| 규격 ID | 규칙 항목 | 세부 로직 | 목적 |
| :--- | :--- | :--- | :--- |
| **[REC-001-A]** | **장르·무드 벡터 코사인 유사도** | 장르는 2단 분류(직접 정한 대분류 20개 안팎 + 직접 정한 세부장르)에 **사운드 결 태그(`vibe:*`)** 를 더한다. 곡 장르 벡터는 세부장르 칸 **1.0**, 그 대분류 칸 **0.5**, `vibe:*` 칸 **1.0**. `vibe`는 장르를 가로지르는 태그라 대분류에 묶지 않는다. 곡 무드 벡터는 대분류 무드 표 값의 평균이고, 무드가 이름에 드러나는 세부장르(dream pop, lo-fi 등)와 `vibe:*`는 예외 표 값으로 덮어씀 | 장르가 엉뚱한 곡 방지, 같은 대분류끼리 부분 유사, 장르가 달라도 결이 같은 곡을 잇기 |
| **[REC-001-B]** | **신선도 보정** | $$\text{FinalScore} = \text{Similarity} \times (1 - \lambda \times \text{NormalizedPopularity})$$ $\lambda = 0.35$. 인기도는 최근 12주 Apple 차트 순위 기록에서 계산한 0~1 값(최근 주 1.0, 주마다 ×0.85). 차트 밖 곡은 **아티스트별 iTunes 검색 순서**로 정한다(1위 **0.6**에서 마지막 곡 **0.1**까지 순위에 따라 선형으로). 차트 인기도가 있으면 둘 중 큰 값 | 같은 차트 상위곡만 나오는 문제 방지 |
| **[REC-001-C]** | **날씨 → 무드 규칙 표** | 날씨 상태(8종) 무드 + 기온 구간(5℃ 미만, 5~15℃, 15~25℃, 25℃ 이상) 무드 + 시간대 무드의 합. 기온·시간대 규칙은 음수 값을 가질 수 있고, 합한 뒤 **0보다 작은 무드는 0**으로 맞춘다. 시각은 서버 시간대 기준. 표는 데이터 파일이며 사용자가 검토함. **LLM은 기본값으로 쓰지 않음** (호출마다 결과가 달라지므로) | 같은 날씨·시간대에 일관된 분위기, 추운 맑은 날에 여름 곡이 나오지 않게 |
| **[REC-001-D]** | **선택과 다양성** | 점수 0 초과 곡을 점수순으로 모으되 **한 가수는 최대 5곡까지만** 담아 상위 **100곡**을 만들고, 그 안에서 점수 비례 가중 무작위로 고른 뒤 **한 아티스트 최대 2곡**, 최대 **20곡**. 20곡이 안 되면 있는 만큼 응답, **0곡이면 실패** | 고정 카탈로그에서도 매번 같은 결과가 나오지 않게, 가수당 곡이 많아도 후보가 몇 가수에 몰리지 않게 |
| **[REC-001-E]** | **디깅 유사도** | 유사도 = **0.55** × 장르·결 벡터 코사인 + **0.25** × 무드 벡터 코사인 + **0.20** × 연결망 점수. 연결망 점수: 두 가수 중 한쪽이라도 상대를 가수 사전의 `related`에 적었으면 **1.0**, 둘의 `related`에 같은 가수가 하나 이상 있으면 **0.4**, 같은 가수면 **0.5**, 그 밖이거나 시드 가수가 사전에 없으면 **0**. 시드 곡 자신은 제외(같은 가수 다른 곡은 [REC-001-D] 상한 2곡 안에서 허용) | 장르만 보면 엉뚱한 가수가, 연결망만 보면 같은 가수의 다른 스타일 곡이 섞이므로 둘을 함께 |
| **[REC-001-F]** | **디깅 시드 해석 순서** | ① 시드 곡명+아티스트의 정규화 키로 카탈로그 일치 곡의 장르 → ② 장르 직접 지정 표 → ③ 시드 가수가 가수 사전에 있으면 그 `genres + vibes` → ④ iTunes Search 곡 장르 실시간 조회(**재시도 없이 한 번**) → ⑤ 그래도 장르가 없거나, 모든 후보의 유사도가 0이면 **실패** | 앱 검색에서 온 카탈로그 밖 시드도 처리, 외부 조회가 느려도 요청이 오래 걸리지 않게 |

수치(λ, 100, 5, 2, 1.0/0.5, 0.55/0.25/0.20, 0.6~0.1)는 모두 서버 설정값이며 위가 기본값입니다.

---

## 3. 카탈로그 규칙

| 항목 | 규칙 |
| :--- | :--- |
| **수집원** | Apple Music 차트 RSS(인기도용, 국가 기본 `us, gb, jp, kr`) + **iTunes Search**: 가수 사전의 가수마다 사전에 적은 스토어(`us`/`jp`)에서 가수명으로 검색(`attribute=artistTerm`), **가수당 기본 30곡**. Discogs 덤프와 MusicBrainz는 쓰지 않는다 ([ADR-0012](../../adr/ADR-0012-itunes-catalog-and-curated-music-dictionary.md)) |
| **선택 기준** | 가수 사전(`seed-artists.json`)에 있는 가수의 곡 중 **가수 이름이 일치하는 곡**(정규화 키 기준, 별칭 인정, `feat.` 표기 무시). 곡이 아닌 제목(`Bonus Tracks` 같은 보너스 묶음·자리 표시, `Disc 1`·`Side A` 같은 디스크·면 머리, `Intro`·`Outro`·`Interlude`·`Skit`뿐인 트랙, 팬미팅·인터뷰·메이킹·코멘터리 같은 영상 부록 제목)은 제외. 라이브·리믹스·리마스터는 제외하지 않고 같은 곡으로 합친다. 기준은 교체 가능한 규칙으로 둔다 |
| **구성** | 1차 약 300명(핵심 5개 씬) × 30곡(약 9천 곡)으로 적재·측정한 뒤 약 1,000명(15개 씬, 약 3만 곡)으로 넓힌다. **해외곡 70% 이상**은 가수 사전 비율로 보장. 국내곡이 부족해도 해외곡은 반드시 있어야 함. 넓힐 때는 가수를 추가한다 |
| **장르** | ① 장르 직접 지정 표 → 없으면 ② **가수 사전의 `genres + vibes`와 iTunes 곡 장르(`primaryGenreName`, 소문자)의 합집합**. 장르를 외부에서 받지 않고 우리가 직접 정하므로 **가수 장르를 그 가수 곡의 기본값으로 쓴다.** 곡마다 다르면 ①로 덮어쓴다. 세부장르의 대분류는 장르 분류 표(`genre-taxonomy.json`)의 수동 매핑으로 정함 |
| **장르 직접 지정** | `track-genres.json`에 `곡명\|아티스트` → 장르 목록을 적으면 다른 출처보다 우선하고, **카탈로그에 없는 곡이면 새 곡으로 추가**한다. 곡명 표기 차이(feat., 괄호, 대소문자)는 정규화 키([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md))로 맞춤. 다음 수집 또는 서버 재시작 때 반영 |
| **가수 사전** | `seed-artists.json`의 각 가수는 `name, aliases, store, genres, vibes, related`를 가진다. `store`는 `us`·`jp` 중 하나(iTunes Search `kr` 스토어는 곡 검색이 0건이라 한국 가수도 `us`에서 한글 이름으로 검색, 2026-10-27 확인), `genres`·`vibes`는 장르 분류 표에 있는 값, `related`는 사전에 있는 가수, 이름·별칭 중복 없음. **하나라도 어기면 서버 기동 실패**. 사람이 검토해 넣는다 |
| **같은 곡 판정** | ISRC가 있으면 ISRC, 없으면 정규화 키 ([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md)). 가장 이른 발매일을 남긴다. **표시 제목은 가장 깔끔한 제목**: 괄호·` - ` 꼬리가 없는 제목 → 더 많이 받은 제목 → 더 짧은 제목 순 |
| **수집 주기** | **수동이 기본**: 기동 시 자동 수집(`on-startup`)과 주간 자동 수집(`cron`)은 **기본 꺼짐**이며 설정으로 켤 수 있다. 수집은 동시에 하나만 실행 |
| **구조** | 수집원, 가수 사전, 카탈로그 저장소는 각각 교체 가능한 구현체로 둔다. 추천 엔진과 수집 흐름은 특정 저장소·수집원 형식을 모른다 |
| **수집 중 응답** | 기존 카탈로그로 응답. 수집이 끝나면 새 카탈로그로 한 번에 교체 |
| **부분 실패** | 수집원 하나, 가수 하나의 검색이 실패해도 나머지 곡은 저장 |
| **외부 호출 제한** | iTunes 분당 약 20회(호출 간격 3초) |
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
  - [ADR-0011: 카탈로그 초기 구축을 Discogs 덤프 일괄 적재로](../../adr/ADR-0011-discogs-dump-catalog-import.md) (대체됨)
  - [ADR-0012: iTunes 수집과 직접 만든 음악 사전](../../adr/ADR-0012-itunes-catalog-and-curated-music-dictionary.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 엔진: `Back/domain/.../recommendation/` (`TrackVectorizer`, `CatalogSnapshot`, `NoveltyDecayScoring`, `TrackSelector`, `CatalogWeatherRecommender`, `CatalogSimilarTrackRecommender`)
- 카탈로그: `Back/domain/.../catalog/` (`RefreshCatalogUseCase`, `TrackTitleRules`, `CatalogSnapshotReloader`, `GenreOverrides`), 가수 사전 `Back/domain/.../recommendation/ArtistProfileRegistry.kt`
- 어댑터: `Back/infrastructure/.../catalog/SqliteTrackCatalog.kt`, `table/`, `apple/` / 조립: `Back/app/.../config/RecommendationConfiguration.kt`, `CatalogRefreshScheduler.kt`
- 표 파일: `Back/app/src/main/resources/recommendation/genre-taxonomy.json`, `genre-mood.json`, `weather-mood.json`, `seed-artists.json`, `track-genres.json`

### 주요 값 및 원문 표현식
- `λ 0.35, 후보 100곡(가수당 5곡까지), 아티스트당 2곡, 결과 20곡, iTunes 가수당 30곡·호출 간격 3초, 세부장르 1.0 / 대분류 0.5 / vibe 1.0, 디깅 0.55 장르·결 / 0.25 무드 / 0.20 연결망, 연결망 1.0·0.4·0.5, 차트 밖 인기도 0.6~0.1, 인기도 12주·주당 ×0.85, 차트 국가 us·gb·jp·kr`

### 검증 방법
- domain: `SparseVectorTests`, `TrackVectorizerTests`, `TrackSelectorTests`, `CatalogWeatherRecommenderTests`, `CatalogSimilarTrackRecommenderTests`, `RefreshCatalogUseCaseTests`, `ArtistProfileRegistryTests`, `TrackTitleRulesTests`
- infrastructure: `ITunesArtistTrackSourceTests`, `SqliteTrackCatalogTests`, `TableAdaptersTests`, `FileGenreOverridesTests` / app: `RecommendationWiringTests`, `DefaultRecommenderWiringTests`, 가수 사전 검증 테스트
- 실측: iTunes 1차 적재 후 기록 (이전 Discogs 실측 2026-10-26: 6.9만 곡, 캐시 미스 0.8~1.8초)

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
    SC --> SEL[상위 100곡 가중 무작위<br/>후보는 가수당 5곡 · 결과는 아티스트당 2곡 · 20곡<br/>REC-001-D]
```

### 변경 이력
- `2026-10-27 후보 100곡을 모을 때 가수당 5곡까지(가수당 30곡 수집 뒤 디깅이 10~14곡에 그침), 가수 사전 스토어에서 kr 제외(iTunes 곡 검색 0건)`
- `2026-10-27 Discogs 덤프·MusicBrainz 폐기 → iTunes 스토어별 수집(가수당 30곡) + 가수 사전(genres·vibes·related). 가수 장르를 곡 기본 장르로 허용(직접 정하므로), vibe 태그, 디깅에 연결망 점수(0.55/0.25/0.20), 시드 해석에 가수 사전·iTunes 실시간 조회, 차트 밖 인기도는 iTunes 순서, 기온 4구간·음수 가중치·0 클램프 (ADR-0012)`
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
