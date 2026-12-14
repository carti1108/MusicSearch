# [REC-001] 자체 순수 장르 그래프 · 2D 좌표 · 크레이트 엔진 (백엔드 내장)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | 2D 장르 맵(`GET /api/v1/genres/map`), 세부장르 크레이트(`GET /api/v1/genres/{id}/crate`), 세부장르 제안(`POST /api/v1/genres/suggest`), 시드 디깅 | `Back` (`:domain` 장르 그래프·좌표 엔진, `:infrastructure` 카탈로그·사전 어댑터) | 2026-12-12 |

---

## 1. 정책 개요
주관적 감정 무드(`weather-mood.json`, `genre-mood.json`)와 날씨 추천을 전면 제거하고, **백엔드에 내장된 다계층 장르 그래프 + 아티스트 공출현·연결망 + iTunes 수집 카탈로그**만으로 2D 공간 장르 맵 좌표, 인접 세부장르 관계, 세부장르별 대표 크레이트(앨범·트랙)를 계산합니다. Last.fm과 외부 LLM은 쓰지 않습니다.

---

## 2. 엔진 상세 규칙

| 규격 ID | 규칙 항목 | 세부 로직 | 목적 |
| :--- | :--- | :--- | :--- |
| **[REC-001-A]** | **순수 다계층 장르 그래프 (무드 제거)** | `genre-taxonomy.json`은 대분류(`categoryId`)·계보/뿌리(`parentIds`)·명시적 인접/융합(`relatedIds`)을 갖는 유향·무향 그래프로 정의한다. 감정 무드(`genre-mood.json`, `weather-mood.json`) 벡터는 사용하지 않는다 | 주관적 감정 분류를 배제하고 음악적 계통과 장르 계보의 해상도를 극대화 |
| **[REC-001-B]** | **세부장르 간 유사도 & 2D 좌표 산출** | 두 세부장르 간 유사도는 **장르 그래프 거리(계층·파생·융합)** 와 **`seed-artists.json` 아티스트 공출현(Co-occurrence) · `related` 연결망**의 가중 합으로 계산한다: 유사도 = **0.40** × 그래프 점수(계보·인접 직접 연결 **1.0**, 부모 공유 = **0.6** × min(1, 공유한 부모들의 가중치 합 ÷ 두 장르 중 적은 부모 수), 부모 가중치 = 1 − ln(그 부모의 하위 장르 수) ÷ ln(사전 장르 수), 대분류가 같으면 이 값과 **0.3** 중 큰 값, 대분류만 같음 **0.3**, 그 밖 0) + **0.40** × 공출현(두 장르를 쓰는 가수 집합의 Jaccard) + **0.20** × 연결망(두 장르 가수 중 상대 장르의 다른 가수와 `related`로 이어진 비율). 두 세부장르 중 하나라도 쓰는 가수가 없으면 유사도 = 그래프 점수(가중치 **1.0**)다. 지도에 오르는 세부장르는 **장르 사전의 모든 세부장르**이고, id는 소문자·공백을 하이픈으로 바꾼 이름이다. 2D 좌표 `(x, y)`는 장르 사전을 만들 때 가져오기 도구가 거리 = 1 − 유사도로 **t-SNE**(perplexity **30**, 행마다 가까운 이웃 **91**개에만 이웃 확률, **1,000**회 반복, 고정 시작값)를 돌려 `genre-layout.json`에 저장한다(−1~1 정규화, [ADR-0023](../../adr/ADR-0023-genre-map-layout-tsne-precomputed.md)). 서버는 기동 시 이 파일을 읽고, 파일의 세부장르 목록이 장르 사전과 다르거나, 파일에 적힌 장르 사전·가수 사전 해시(SHA-256)가 현재 파일과 다르면 **서버 기동 실패**. 유사도 상위 **6개** 인접 세부장르(`neighborIds`, 0점 제외)는 서버 기동 시 산출해 좌표와 함께 메모리에 캐싱한다 | 수동 좌표 입력 없이 EverySound식 2D 공간 배치를 자동·결정적으로 생성 |
| **[REC-001-C]** | **날씨 · 무드 규칙 폐기** | 날씨 추천(`GET /api/v1/curation/weather`)과 무드 규칙 표는 **2026-12-03 폐기** ([ADR-0014](../../adr/ADR-0014-archive-first-pure-genre-graph-and-2d-map.md)) | 상황별 딸깍 추천 제거 |
| **[REC-001-D]** | **크레이트 선택과 다양성** | 특정 세부장르 크레이트(`GET /api/v1/genres/{genreId}/crate`) 조회 시, 해당 세부장르에 속한 카탈로그 곡·앨범을 인기도 감쇄($\lambda=0.35$, 12주 Apple 차트 + 차트 밖 iTunes 순서 0.6~0.1)로 점수화해 **한 아티스트 최대 2곡**, 최대 **20건** 응답. 0건이면 `TRACKS_UNAVAILABLE`. **곡 소속**: 곡 장르 이름의 id(소문자, 공백→하이픈)가 `genreId`와 같으면 그 세부장르 곡이며 유사도는 1.0. 장르 사전에 없는 `genreId`는 `GENRE_NOT_FOUND`. **대표 앨범**: 크레이트 순서(점수·다양성 규칙 적용)에서 수록곡이 처음 나온 순서대로 겹치지 않는 `albumId` 최대 **10건**, 앨범이 없는 곡은 건너뜀. 앨범 필드는 `id, title, artist, imageUrl`(보강될 때만) | 특정 씬의 대표작과 깊이 있는 숨은 작품을 균형 있게 청음 |
| **[REC-001-E]** | **세부장르 자동 제안 (`suggest`)** | `POST /api/v1/genres/suggest`는 ① 카탈로그 일치 곡/앨범의 장르 → ② 장르 직접 지정 표(`track-genres.json`) → ③ 가수 사전(`seed-artists.json`)의 `genres` → ④ iTunes Search 실시간 장르 조회(재시도 없음) 순서로 세부장르 ID 목록을 제안한다. **① 카탈로그**는 같은 곡(정규화 키)을 먼저 찾고, 없으면 앨범 제목+가수가 같은 카탈로그 곡들의 장르를 합친다. **단계 넘김**: 각 단계의 장르 중 장르 사전에 있는 세부장르만 남기고, 1개 이상 남은 첫 단계의 결과를 쓴다(0개면 다음 단계). **④ 실패**(타임아웃·HTTP 오류)는 미일치로 보고 200 + 빈 목록. 응답은 `suggestedGenres: [{id, displayName, categoryId}]`(id 순), 어디에도 없으면 빈 목록. `title`·`artist` 공백·200자 초과는 `INVALID_REQUEST` | 아카이브 기록 시 초기 분류 마찰을 줄이되 최종 확정권은 사용자에게 부여 |
| **[REC-001-F]** | **곡 식별자 및 앱별 보강 계승** | 곡 식별자(ISRC 우선, 정규화 키)와 고른 음악 앱(`SET-002`) 기준 링크·선택적 이미지 보강은 폐기된 `WTR-010`·`WTR-011`의 규칙을 그대로 계승한다 | 기존 iTunes·Spotify 링크/이미지 인프라 무중단 재사용 |
| **[REC-001-G]** | **시드 디깅 유사도와 시드 해석** | `GET /api/v1/curation/similar`의 유사도 = **0.75** × 장르 벡터 코사인(세부장르 칸 **1.0**, 대분류 칸 **0.5**) + **0.25** × 가수 연결망 점수(한쪽이라도 `related`에 적었으면 **1.0**, 같은 가수 **0.5**, 서로의 `related`에 같은 가수가 있으면 **0.4**, 그 밖이나 시드 가수가 사전에 없으면 **0**). 무드는 쓰지 않는다. 시드 장르는 [REC-001-E]와 같은 ①~④ 순서로 찾고, 못 찾거나 모든 후보 유사도가 0이면 `TRACKS_UNAVAILABLE`. 시드 곡 자신은 제외하고 결과는 [REC-001-D]와 같은 다양성 규칙(아티스트당 2곡, 최대 20곡) | 장르만 보면 엉뚱한 가수가, 연결망만 보면 같은 가수의 다른 스타일 곡이 섞이므로 둘을 함께 |

수치($\lambda=0.35$, 아티스트당 2곡, 최대 20건, 차트 밖 인기도 0.6~0.1, 디깅 0.75/0.25)는 서버 설정값이며 위가 기본값입니다.

---

## 3. 카탈로그 규칙

| 항목 | 규칙 |
| :--- | :--- |
| **수집원** | Apple Music 차트 RSS(인기도용, 국가 기본 `us, gb, jp, kr`) + **iTunes Search**: 가수 사전의 가수마다 사전에 적은 스토어(`us`/`jp`)에서 가수명으로 검색(`attribute=artistTerm`), **가수당 기본 30곡**. Discogs 덤프와 MusicBrainz는 쓰지 않는다 ([ADR-0012](../../adr/ADR-0012-itunes-catalog-and-curated-music-dictionary.md)). 장르 사전 생성에는 MusicBrainz 장르 목록을 쓴다 ([ADR-0021](../../adr/ADR-0021-genre-taxonomy-from-musicbrainz-wikidata.md)) |
| **선택 기준** | 가수 사전(`seed-artists.json`)에 있는 가수의 곡 중 **가수 이름이 일치하는 곡**(정규화 키 기준, 별칭 인정, `feat.` 표기 무시). 곡이 아닌 제목(`Bonus Tracks` 같은 보너스 묶음·자리 표시, `Disc 1`·`Side A` 같은 디스크·면 머리, `Intro`·`Outro`·`Interlude`·`Skit`뿐인 트랙, 팬미팅·인터뷰·메이킹·코멘터리 같은 영상 부록 제목)은 제외. 라이브·리믹스·리마스터는 제외하지 않고 같은 곡으로 합친다. 기준은 교체 가능한 규칙으로 둔다 |
| **구성** | 1차 약 300명(핵심 5개 씬) × 30곡(약 9천 곡)으로 적재·측정한 뒤 약 1,000명(15개 씬, 약 3만 곡)으로 넓힌다. **해외곡 70% 이상**은 가수 사전 비율로 보장. 국내곡이 부족해도 해외곡은 반드시 있어야 함. 넓힐 때는 가수를 추가한다 |
| **장르** | ① 장르 직접 지정 표 → 없으면 ② **가수 사전의 `genres`와 iTunes 곡 장르(`primaryGenreName`, 소문자)의 합집합**. 장르를 외부에서 받지 않고 우리가 직접 정하므로 **가수 장르를 그 가수 곡의 기본값으로 쓴다.** 곡마다 다르면 ①로 덮어쓴다. 장르 사전은 가져오기 도구로 만든다([ADR-0021](../../adr/ADR-0021-genre-taxonomy-from-musicbrainz-wikidata.md)). 대분류는 속한 장르(없으면 뿌리 장르)를 따라 올라가 정하고, 정해지지 않은 장르는 AI 초안 + 사람 검토로 정한다 ([ADR-0022](../../adr/ADR-0022-genre-relations-musicbrainz-dump-and-wikipedia.md)) |
| **장르 직접 지정** | `track-genres.json`에 `곡명\|아티스트` → 장르 목록을 적으면 다른 출처보다 우선하고, **카탈로그에 없는 곡이면 새 곡으로 추가**한다. 곡명 표기 차이(feat., 괄호, 대소문자)는 정규화 키([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md))로 맞춤. 다음 수집 또는 서버 재시작 때 반영 |
| **장르 사전** | `genre-taxonomy.json`의 각 장르는 `id, name, categoryId, parentIds, relatedIds, aliases, source`를 가진다. 목록은 MusicBrainz 장르, 관계는 MusicBrainz 장르 관계(덤프) → Wikipedia 정보 상자 → 기존 사전 → Wikidata(상위 장르가 없을 때만) 순으로 붙이고, 빈 곳은 AI 초안 + 사람 검토, 기존 445개는 지우지 않는다. 다만 기존 장르 중 같은 뜻의 장르가 따로 있는 것(표기 차이, 줄임말, iTunes 묶음 이름 등)은 그 장르의 별칭으로 합치고, 합칠 목록은 보정 파일에 적는다. 하위 장르로 속한 장르와 뿌리 장르를 모두 상위 장르로 보고, 대분류는 속한 장르로 정하며 속한 장르가 없을 때만 뿌리 장르로 정한다 ([ADR-0022](../../adr/ADR-0022-genre-relations-musicbrainz-dump-and-wikipedia.md)). 대분류는 기존 21개에서 지역 이름 대분류 `kpop`·`jpop`을 `pop`에 합치고 `world`(지역 전통·민속 음악)·`religious`(종교 음악)를 더한 21개이고, 지역은 장르와 따로 다룬다. 합칠 대분류도 보정 파일에 적는다. 음악이 아닌 장르(ASMR, 오디오 드라마, 낭독, 효과음, 바이노럴 비트 등)는 사전에서 뺀다. 새 대분류와 뺄 장르는 보정 파일(`overrides.json`)에 적는다. `source`는 `musicbrainz`·`wikipedia`·`wikidata`·`ai`·`legacy` 중 하나. 가져오기 도구(Gradle 작업)를 손으로 실행해 만들고, 실행 중에는 외부를 호출하지 않는다. 이름 중복, 사전에 없는 장르 참조, 상위 장르 순환, 대분류 누락 중 **하나라도 어기면 서버 기동 실패** |
| **가수 사전** | `seed-artists.json`의 각 가수는 `name, aliases, store, genres, related`를 가진다. `store`는 `us`·`jp` 중 하나(iTunes Search `kr` 스토어는 곡 검색이 0건이라 한국 가수도 `us`에서 한글 이름으로 검색, 2026-10-27 확인), `genres`는 장르 분류 표에 있는 값, `related`는 사전에 있는 가수, 이름·별칭 중복 없음. **하나라도 어기면 서버 기동 실패**. 사람이 검토해 넣는다 |
| **같은 곡 판정** | ISRC가 있으면 ISRC, 없으면 정규화 키 ([WTR-010](../WTR/WTR-010-lastfm-track-normalization-and-identity.md)). 가장 이른 발매일을 남긴다. **표시 제목은 가장 깔끔한 제목**: 괄호·` - ` 꼬리가 없는 제목 → 더 많이 받은 제목 → 더 짧은 제목 순. **앨범(`albumId`·`albumTitle`, iTunes `collectionId`·`collectionName`)은 처음 저장된 값을 유지**하고 비어 있을 때만 채운다(싱글·정규 앨범에 같은 곡이 있어도 바뀌지 않음, id와 제목은 한 쌍으로 다룸) |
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
- 엔진: `Back/domain/.../recommendation/` (`TrackVectorizer`, `CatalogSnapshot`, `NoveltyDecayScoring`, `TrackSelector`, `CatalogSimilarTrackRecommender`)
- 카탈로그: `Back/domain/.../catalog/` (`RefreshCatalogUseCase`, `TrackTitleRules`, `CatalogSnapshotReloader`, `GenreOverrides`), 가수 사전 `Back/domain/.../recommendation/ArtistProfileRegistry.kt`
- 어댑터: `Back/infrastructure/.../catalog/SqliteTrackCatalog.kt`, `table/`, `apple/` / 조립: `Back/app/.../config/RecommendationConfiguration.kt`, `CatalogRefreshScheduler.kt`
- 2D 장르 맵: `Back/domain/.../recommendation/` (`GenreGraph`, `GenreMapCalculator`, `ClassicalMds`, `GenreMap`), `Back/infrastructure/.../table/FileGenreTaxonomy.kt` (`relations` → 그래프), `Back/api/.../genre/GenreMapController.kt`
- 크레이트: `Back/domain/.../curation/GetGenreCrateUseCase.kt` (곡 소속·대표 앨범 10건), `Back/api/.../genre/GenreCrateController.kt`
- 장르 제안: `Back/domain/.../recommendation/SuggestTrackGenresUseCase.kt` (①~④, 단계 넘김), `CatalogSnapshot.findAllByAlbumKey`, `Back/api/.../genre/GenreSuggestController.kt`
- 표 파일: `Back/app/src/main/resources/recommendation/genre-taxonomy.json` (`relations` 포함), `seed-artists.json`, `track-genres.json`

### 주요 값 및 원문 표현식
- `장르 맵 0.40 그래프 / 0.40 공출현 / 0.20 연결망, 그래프 1.0·0.6·0.3, neighborIds 6개, 좌표 −1~1`
- `λ 0.35, 후보 100곡(가수당 5곡까지), 아티스트당 2곡, 결과 20곡, iTunes 가수당 30곡·호출 간격 3초, 세부장르 1.0 / 대분류 0.5, 디깅 0.75 장르 / 0.25 연결망, 연결망 1.0·0.4·0.5, 차트 밖 인기도 0.6~0.1, 인기도 12주·주당 ×0.85, 차트 국가 us·gb·jp·kr`

### 검증 방법
- 장르 맵: domain `GenreGraphTests`, `GenreMapCalculatorTests`(근접·결정성) / api `GenreMapApiTests` / app `RecommendationWiringTests`(실제 사전 근접·계보 오류 기동 실패)
- domain: `SparseVectorTests`, `TrackVectorizerTests`, `TrackSelectorTests`, `CatalogSimilarTrackRecommenderTests`(0.75/0.25 점수), `RefreshCatalogUseCaseTests`, `ArtistProfileRegistryTests`, `TrackTitleRulesTests`
- infrastructure: `ITunesArtistTrackSourceTests`, `SqliteTrackCatalogTests`, `TableAdaptersTests`, `FileGenreOverridesTests` / app: `RecommendationWiringTests`(폐기된 `vibes` 키 기동 실패 포함), 가수 사전 검증 테스트
- 실측: iTunes 1차 적재 후 기록 (이전 Discogs 실측 2026-10-26: 6.9만 곡, 캐시 미스 0.8~1.8초)

### 비고
- `시드 아티스트 목록은 설계자 초안을 사용자가 검토한 뒤 확정`
- `vibe 폐기 전 수집한 카탈로그 곡에는 vibe:* 장르가 남아 있을 수 있다. 가수 검색으로 다시 받은 곡은 수집 때 장르가 바뀌어 사라지고, 차트로만 받은 곡은 남는다`
- `장르가 빈 곡 찾기: sqlite3 ~/.musicsearch/catalog.db "SELECT title, artist FROM tracks WHERE genres_json = '[]'" → 결과를 track-genres.json에 "곡명|아티스트": [장르] 로 추가`

### 추천 흐름
```mermaid
flowchart LR
    S[시드 곡] --> SR[시드 해석<br/>REC-001-G ①~④]
    SR --> SIM[장르 코사인 0.75 + 연결망 0.25<br/>REC-001-G]
    SIM --> SC[인기도 감쇄 λ 0.35]
    SC --> SEL[상위 100곡 가중 무작위<br/>후보는 가수당 5곡 · 결과는 아티스트당 2곡 · 20곡<br/>REC-001-D]
```

### 변경 이력
- `2026-12-14 지역 이름 대분류 kpop·jpop을 pop에 합침(대분류 21개, 소리가 먼 장르는 rock·electronic·ballad·world로), 좌표 파일에 장르 사전·가수 사전 해시를 적고 다르면 기동 실패 (#78)`
- `2026-12-13 2D 좌표를 서버 기동 시 Classical MDS에서 장르 사전 생성 때 t-SNE로 계산해 genre-layout.json에 저장, 목록이 사전과 다르면 기동 실패 (ADR-0023, #78)`
- `2026-12-13 그래프 점수의 부모 공유를 고정 0.6에서 부모 가중치(하위 장르가 많을수록 작음)와 공유 비율로 계산, 대분류가 같으면 최소 0.3 (#78)`
- `2026-12-13 같은 뜻의 장르가 따로 있는 기존 장르는 그 장르의 별칭으로 합침, 합칠 목록은 보정 파일에 기록 (#78)`
- `2026-12-13 대분류에 world·religious 추가(23개), 음악이 아닌 장르는 장르 사전에서 제외, 보정 파일에 새 대분류·제외 장르 기록 (#78)`
- `2026-12-12 장르 관계 출처에 MusicBrainz 덤프·Wikipedia 정보 상자 추가, 뿌리 장르도 상위 장르, 대분류는 속한 장르로, 출처 값 wikipedia 추가 (ADR-0022, #78)`
- `2026-12-12 장르 사전 출처를 MusicBrainz 장르 목록 + Wikidata 관계 + AI 보완으로, 지도에 오르는 장르를 장르 사전 전체로, 가수 없는 장르는 그래프 점수만으로 유사도 (ADR-0021, #78)`
- `2026-12-04 REC-001-E 구체화: 카탈로그 곡→앨범 매칭, 사전 세부장르 0개면 다음 단계, iTunes 실패는 빈 목록 200, 응답 필드 (#26)`
- `2026-12-04 REC-001-D에 크레이트 곡 소속(장르 id 일치)·대표 앨범 최대 10건 규칙 추가 (#25)`
- `2026-12-04 같은 곡 판정에 앨범 규칙 추가: 카탈로그에 albumId·albumTitle 저장, 처음 값 유지·빈 값만 채움 (#24)`
- `2026-12-04 REC-001-G 신설: 디깅 유사도를 장르 0.75 + 연결망 0.25로(무드 제거), 시드 해석 순서 명시. 가수 사전·곡 장르에서 vibe 폐기 (#23, ADR-0014)`
- `2026-12-04 REC-001-B 수치 확정: 그래프 0.40(1.0/0.6/0.3)·공출현 0.40(Jaccard)·연결망 0.20, 활성 세부장르 기준, Classical MDS·−1~1 정규화, neighborIds 상위 6개 (#22)`
- `2026-12-03 개정: 날씨·무드 규칙(weather-mood, genre-mood) 전면 제거, 순수 다계층 장르 그래프 + 아티스트 공출현 기반 2D 좌표 산출·세부장르 크레이트·자동 제안 엔진으로 전환 (ADR-0014)`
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
