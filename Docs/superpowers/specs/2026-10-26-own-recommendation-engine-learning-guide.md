# 자체 추천 엔진 학습 가이드 (Swift/iOS 개발자용)

> **목적**: Kotlin과 Spring Boot에 익숙하지 않은 iOS(Swift) 개발자가 이번 **자체 추천 엔진(#14)** 의 전체 흐름, 추천 수식, 데이터 수집 원리, 그리고 코드 구조를 직관적으로 이해할 수 있도록 정리한 문서입니다.
> 이 문서를 읽고 나면 [추천 표·시드 아티스트 검토 문서](./2026-10-25-recommendation-tables-review.md)의 숫자가 추천 결과에 어떤 영향을 주는지 판단하고 승인(Task 15 Step 4)할 수 있습니다.

---

## 💡 시작하기 전에: 왜 폴더 경로가 이렇게 깊은가요?

백엔드 코드를 열면 `Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/...`처럼 폴더가 7~8단계씩 중첩되어 있어 당황스러울 수 있습니다.

- **이유**: Java/Kotlin(JVM) 생태계의 표준 규칙이 **`모듈/src/main/kotlin/` + `역도메인 패키지 경로(com.musicsearch.back...)`** 이기 때문입니다. Swift에서는 폴더 구조와 네임스페이스가 분리되어 있지만, JVM에서는 패키지 이름(`package com.musicsearch.back.domain`)이 곧 폴더 경로입니다.
- **해결 팁**: IntelliJ IDEA(또는 Android Studio) 프로젝트 트리 우측 상단의 ⚙️(톱니바퀴) 아이콘 → **`Tree Appearance` → `Compact Middle Packages`** 가 켜져 있으면, 중간의 빈 폴더들이 `com.musicsearch.back.domain` 한 줄로 깔끔하게 접혀 보입니다.

---

## 1. 요청 하나의 흐름 (End-to-End Request Flow)

iOS 앱에서 **디깅(유사곡 추천)** 이나 **날씨 추천** API를 호출했을 때, 서버 안에서 어떤 객체들을 거쳐 응답이 나가는지 따라가 봅니다.

> **Swift 비유**:
> `Controller`는 URL 요청을 받는 입구(라우터), `UseCase`는 RIBs의 `Interactor` 본체, `Recommender`·`Enricher`·`Cache`는 `Interactor`가 주입받아 호출하는 `Protocol`(Service/Repository)입니다.

### 1.1 전체 흐름 다이어그램

```mermaid
sequenceDiagram
    autonumber
    actor iOS as iOS App
    participant Ctrl as Controller (api)
    participant UC as UseCase (domain)
    participant Cache as Redis Cache (infra)
    participant Rec as CatalogRecommender (domain)
    participant Snap as CatalogSnapshot (메모리)
    participant Spot as SpotifyMetadataEnricher (infra)

    iOS->>Ctrl: GET /api/v1/curation/similar 또는 /weather
    Ctrl->>UC: execute(...)
    UC->>Cache: 1. 캐시 조회 (0.5초 타임아웃, 장애 시 무시)
    alt 캐시 HIT
        Cache-->>UC: 캐시된 20곡 반환
        UC-->>Ctrl: 즉시 반환
    else 캐시 MISS
        Cache-->>UC: null
        UC->>Rec: 2. recommend(시드 또는 날씨, limit = 20)
        Rec->>Snap: 3. 메모리에 떠 있는 5만 곡 벡터 조회 (DB 안 감!)
        Note over Rec,Snap: 코사인 유사도 계산 → 인기도 감쇄 점수<br/>→ 상위 100곡 중 가중 무작위 20곡 선택 (아티스트당 최대 2곡)
        Snap-->>Rec: 선택된 20곡 (CatalogTrack)
        Rec-->>UC: 추천 20곡 반환
        UC->>Spot: 4. 20곡 병렬로 Spotify 앨범아트·미리듣기 보강 (최대 3초)
        Spot-->>UC: 보강된 20곡
        UC->>Cache: 5. Redis에 저장 (보강 성공 시 TTL 30분, 0곡 보강 시 5분)
        UC-->>Ctrl: 최종 결과 반환
    end
    Ctrl-->>iOS: 200 OK (JSON 20곡)
```

### 1.2 경로 A: 디깅 추천 (`GET /api/v1/curation/similar?title=...&artist=...`)

사용자가 특정 곡(시드 곡)과 비슷한 곡 20개를 요청할 때의 경로입니다.

1. **[`SimilarTracksController`](../../../Back/api/src/main/kotlin/com/musicsearch/back/api/curation/SimilarTracksController.kt)** (`api` 모듈)
   - 쿼리 파라미터 `title`, `artist`를 받아 [`FindSimilarTracksUseCase.execute(title, artist)`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/curation/FindSimilarTracksUseCase.kt)를 호출합니다.
2. **[`FindSimilarTracksUseCase`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/curation/FindSimilarTracksUseCase.kt)** (`domain` 모듈)
   - **입력 검증**: 곡명·아티스트명이 비어 있거나 200자(`MAX_SEED_LENGTH`)를 넘으면 즉시 `InvalidSeedException`(`400 INVALID_REQUEST`)을 던집니다.
   - **캐시 확인**: [`SimilarTracksCache`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/curation/SimilarTracksCache.kt) (구현체: [`RedisSimilarTracksCache`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/cache/RedisSimilarTracksCache.kt))에서 `curation:similar:v1:{정규화_시드_키}`를 찾습니다. 있으면 바로 반환합니다.
3. **[`CatalogSimilarTrackRecommender`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogSimilarTrackRecommender.kt)** (`domain` 모듈)
   - **시드 곡 장르 파악 (`resolveSeedGenres`)**: iOS에서 넘어온 시드 곡이 어떤 장르인지 다음 순서로 찾습니다 (**아티스트 장르는 쓰지 않습니다** — 같은 아티스트라도 곡마다 장르가 다르기 때문).
     1. 메모리 카탈로그([`CatalogSnapshot`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogSnapshot.kt))에 같은 곡이 있으면 그 곡의 장르 사용
     2. 수동 지정 파일([`track-genres.json`](../../../Back/app/src/main/resources/recommendation/track-genres.json))에 있으면 그 장르 사용
     3. 둘 다 없으면 실시간으로 MusicBrainz API([`MusicBrainzGenreSource`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/musicbrainz/MusicBrainzGenreSource.kt))에 곡 녹음 장르를 1회 조회 (지연 방지를 위해 재시도 없음)
     4. 그래도 장르를 못 찾으면 `SourceUnavailableException`(`502 TRACKS_UNAVAILABLE`) 발생 → iOS에서 실패 알럿 표시
   - **스냅샷·점수·선택**: 찾은 시드 장르로 **장르 벡터**와 **무드 벡터**를 만들고, 메모리에 올라와 있는 전체 카탈로그 곡들과 비교해([`NoveltyDecayScoring`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/ScoringPolicy.kt)) 상위 100곡을 추린 뒤, [`TrackSelector`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackSelector.kt)로 20곡을 뽑습니다(시드 곡 자신은 제외).
4. **[`SpotifyMetadataEnricher`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/spotify/SpotifyMetadataEnricher.kt)** (`infrastructure` 모듈)
   - 뽑힌 20곡에는 앨범 아트 URL이 없으므로, Spotify Search API를 최대 8개씩 병렬(Virtual Thread)로 호출해 고화질 앨범 커버 등을 채웁니다.
5. **[`RedisSimilarTracksCache`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/cache/RedisSimilarTracksCache.kt)** (`infrastructure` 모듈)
   - 결과를 Redis에 30분(Spotify 보강이 1곡도 안 됐으면 5분) 동안 캐시하고 응답합니다. Redis가 꺼져 있어도 에러를 내지 않고(fail-open) 그대로 응답합니다.

### 1.3 경로 B: 날씨 추천 (`GET /api/v1/curation/weather?latitude=...&longitude=...`)

위도·경도 기반 날씨에 어울리는 곡 20개를 추천할 때의 경로입니다. **앞뒤의 캐시·Spotify 보강·선택 구조는 디깅과 100% 동일**하며, 가운데 추천기만 다릅니다.

1. **[`WeatherCurationController`](../../../Back/api/src/main/kotlin/com/musicsearch/back/api/curation/WeatherCurationController.kt)** → **[`CurateMusicForWeatherUseCase`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/curation/CurateMusicForWeatherUseCase.kt)**
   - 위도·경도를 격자 좌표로 반올림해 [`RedisCurationCache`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/cache/RedisCurationCache.kt) (`curation:weather:v2:{lat}:{lon}`)를 먼저 확인합니다.
   - 캐시 미스 시 날씨 API(`WeatherProvider`)로 현재 날씨(상태·기온)를 가져옵니다.
2. **[`CatalogWeatherRecommender`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogWeatherRecommender.kt)** (`domain` 모듈)
   - [`RuleWeatherMoodMapper`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/table/RuleWeatherMoodMapper.kt)를 통해 **(날씨 상태 + 기온 + 현재 시각) → 목표 무드 벡터**를 만듭니다.
   - 메모리 스냅샷([`CatalogSnapshot`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogSnapshot.kt))의 각 곡 **무드 벡터**와 코사인 유사도를 구하고, 같은 점수 계산기([`NoveltyDecayScoring`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/ScoringPolicy.kt))와 선택기([`TrackSelector`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackSelector.kt))로 20곡을 뽑습니다.
3. 이후 **Spotify 보강 → Redis 캐시 저장 → 응답**은 디깅과 같습니다.

---

## 2. 추천 계산을 숫자 예시로 따라가기

코드에서 사용하는 벡터([`SparseVector`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/SparseVector.kt))는 거대한 행렬이 아니라, **Swift의 `[String: Double]` 딕셔너리(값이 0이 아닌 키만 저장)** 와 똑같습니다.

실제 숫자로 곡 하나가 어떻게 벡터가 되고 점수가 매겨지는지 계산해 봅니다.

### 2.1 곡의 장르 벡터 (`TrackVectorizer.genreVector`)

- **규칙** ([`TrackVectorizer.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackVectorizer.kt)):
  - 곡이 가진 **세부장르** 칸에 **`1.0`**
  - 그 세부장르가 속한 **대분류(`cat:대분류`)** 칸에 **`0.5`** ([`genre-taxonomy.json`](../../../Back/app/src/main/resources/recommendation/genre-taxonomy.json) 기준)
- **왜 대분류에 0.5를 주나요?**
  - 시드 곡이 `synth-pop`이고 후보 곡이 `dance-pop`일 때, 세부장르 이름은 다르지만 둘 다 대분류 `cat:pop`(`0.5`)을 공유하므로 **"같은 팝 계열이라 어느 정도 비슷하다"** 는 점수가 자연스럽게 나오게 하기 위해서입니다.

> **🔢 숫자 예시**:
> - **곡 A (시드 곡)**: 장르가 `["synth-pop"]` (대분류 `pop`)
>   - 곡 A의 장르 벡터 = `["synth-pop": 1.0, "cat:pop": 0.5]`
> - **곡 B (후보 1 — 완전히 같은 세부장르)**: 장르가 `["synth-pop"]`
>   - 곡 B의 장르 벡터 = `["synth-pop": 1.0, "cat:pop": 0.5]`
> - **곡 C (후보 2 — 다른 세부장르지만 같은 대분류 `pop`)**: 장르가 `["dance-pop"]`
>   - 곡 C의 장르 벡터 = `["dance-pop": 1.0, "cat:pop": 0.5]`

### 2.2 곡의 무드 벡터 (`TrackVectorizer.moodVector`)

무드 차원은 총 8개(`calm`, `bright`, `energetic`, `sad`, `dreamy`, `warm`, `dark`, `romantic`)입니다.

- **규칙** ([`TrackVectorizer.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackVectorizer.kt), [`genre-mood.json`](../../../Back/app/src/main/resources/recommendation/genre-mood.json)):
  1. 곡의 장르마다 **세부장르 예외 표(`overrides`)** 에 값이 있으면 대분류 무드 대신 **예외 무드**를 씁니다 (예: `dream pop`은 대분류가 `pop`이지만 밝고 신나는 대신 몽환적임).
  2. 예외 표에 없는 일반 장르는 **대분류의 무드**를 가져옵니다.
  3. 곡에 장르가 여러 개면 각 장르에서 나온 무드 벡터들의 **평균(산술 평균)** 을 냅니다.

> **🔢 숫자 예시**:
> - **예시 1 (일반 장르)**: 곡의 장르가 `["synth-pop", "rock"]`인 경우
>   - `synth-pop` → 예외 없음 → 대분류 `pop` 무드: `[bright: 0.8, energetic: 0.5, romantic: 0.3]`
>   - `rock` → 예외 없음 → 대분류 `rock` 무드: `[energetic: 0.9, dark: 0.3]`
>   - **두 장르의 평균 (나누기 2)**:
>     - `bright`: `0.8 / 2 = 0.4`
>     - `energetic`: `(0.5 + 0.9) / 2 = 0.7`
>     - `romantic`: `0.3 / 2 = 0.15`
>     - `dark`: `0.3 / 2 = 0.15`
>   - 최종 무드 벡터 = `[bright: 0.4, energetic: 0.7, romantic: 0.15, dark: 0.15]`
>
> - **예시 2 (예외 덮어쓰기)**: 곡의 장르가 `["dream pop"]`인 경우
>   - `dream pop`은 대분류가 `pop`이지만, **세부장르 예외 표**에 `[dreamy: 1.0, calm: 0.5]`가 등록되어 있음.
>   - 따라서 `pop` 무드(`bright: 0.8` 등)는 무시하고 **`[dreamy: 1.0, calm: 0.5]`로 덮어씁니다.**

### 2.3 날씨 무드 벡터 (`RuleWeatherMoodMapper.moodOf`)

- **규칙** ([`RuleWeatherMoodMapper.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/table/RuleWeatherMoodMapper.kt), [`weather-mood.json`](../../../Back/app/src/main/resources/recommendation/weather-mood.json)):
  $$\text{날씨 무드 벡터} = \text{날씨 상태 무드} + \text{기온 구간 무드} + \text{시간대 무드}$$

> **🔢 숫자 예시**: **비 오는(`RAIN`) 겨울 저녁 6시(`18:00`, 노을), 기온 `3℃`** 일 때
> 1. **상태 (`RAIN`)**: `[calm: 0.8, sad: 0.6, romantic: 0.3]`
> 2. **기온 (`5℃ 미만`)**: `[warm: 0.6, calm: 0.3]`
> 3. **시간대 (`17:00~20:00 노을`)**: `[romantic: 0.4, warm: 0.3, dreamy: 0.2]`
> - **합산 결과 (날씨 무드 벡터)**:
>   - `calm`: `0.8 + 0.3 = 1.1`
>   - `warm`: `0.6 + 0.3 = 0.9`
>   - `romantic`: `0.3 + 0.4 = 0.7`
>   - `sad`: `0.6`
>   - `dreamy`: `0.2`
>   - *(참고: 합이 1.0을 넘어도 괜찮습니다! 다음 단계인 코사인 유사도는 벡터의 크기가 아니라 **비율(방향)** 만 보기 때문입니다.)*

### 2.4 코사인 유사도 (`SparseVector.cosine`)

두 벡터 $A, B$가 얼마나 비슷한 방향을 가리키는지를 $0.0 \sim 1.0$ 사이 숫자로 계산합니다.

$$\text{Cosine}(A, B) = \frac{\sum (A_i \times B_i)}{\sqrt{\sum A_i^2} \times \sqrt{\sum B_i^2}}$$

- **날씨 추천의 유사도**: `Cosine(날씨 무드 벡터, 곡 무드 벡터)`
- **디깅 추천의 유사도**: 장르 유사도(70%)와 무드 유사도(30%)를 섞습니다 (`moodWeightInSimilarity = 0.3`).
  $$\text{디깅 유사도} = 0.7 \times \text{Cosine}(\text{시드 장르}, \text{후보 장르}) + 0.3 \times \text{Cosine}(\text{시드 무드}, \text{후보 무드})$$

> **🔢 숫자 예시 (2.1의 곡 A와 곡 C 장르 코사인 계산)**:
> - 곡 A (`synth-pop`): `["synth-pop": 1.0, "cat:pop": 0.5]` → 크기 $\sqrt{1.0^2 + 0.5^2} = \sqrt{1.25} \approx 1.118$
> - 곡 C (`dance-pop`): `["dance-pop": 1.0, "cat:pop": 0.5]` → 크기 $\sqrt{1.0^2 + 0.5^2} = \sqrt{1.25} \approx 1.118$
> - 두 벡터에서 겹치는 키는 `"cat:pop"` 하나뿐이므로 내적(분자) = $0.5 \times 0.5 = 0.25$
> - $\text{Cosine}(A, C) = \frac{0.25}{1.118 \times 1.118} = \frac{0.25}{1.25} = \mathbf{0.20}$
> - 즉, 똑같은 `synth-pop`인 곡 B는 장르 유사도가 **`1.0`**, 같은 `pop` 대분류인 `dance-pop` 곡 C는 **`0.2`**, 전혀 다른 `metal` 곡은 **`0.0`** 이 됩니다.

### 2.5 인기도 감쇄 점수 (`NoveltyDecayScoring`)

유사도만으로 줄을 세우면, 점수가 같은 수백 곡 중에서 늘 유명한 메가 히트곡만 상위에 오르거나 반대로 덜 알려진 명곡이 묻힐 수 있습니다. 이를 조절하는 수식이 [`NoveltyDecayScoring`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/ScoringPolicy.kt)입니다.

$$\text{FinalScore} = \text{유사도} \times (1 - 0.35 \times \text{인기도})$$

- 여기서 $\lambda = 0.35$이고, $\text{인기도}$는 $0.0$(차트에 오른 적 없는 곡) ~ $1.0$(최근 차트 부동의 1위 곡) 사이 값입니다.

> **🔢 숫자 예시**: 두 곡 모두 현재 날씨와 무드 유사도가 **`0.80`** 으로 같다면?
> - **초인기 차트 1위 곡 (인기도 `1.0`)**:
>   $$\text{FinalScore} = 0.80 \times (1 - 0.35 \times 1.0) = 0.80 \times 0.65 = \mathbf{0.52}$$
> - **차트 중위권 곡 (인기도 `0.5`)**:
>   $$\text{FinalScore} = 0.80 \times (1 - 0.35 \times 0.5) = 0.80 \times 0.825 = \mathbf{0.66}$$
> - **차트 밖 숨은 명곡 (인기도 `0.0`)**:
>   $$\text{FinalScore} = 0.80 \times (1 - 0.35 \times 0.0) = 0.80 \times 1.0 = \mathbf{0.80}$$
> - **해석**: 무드가 똑같이 잘 맞는다면 차트 밖 숨은 곡(`0.80`)이 메가 히트곡(`0.52`)보다 약 1.5배 높은 가중치를 받아, **디깅/큐레이션답게 신선한 곡이 더 자주 추천**됩니다. (그렇다고 인기곡이 아예 탈락하는 것이 아니라, 다음 단계인 상위 100곡 풀 안에서 가중치 비율로 함께 뽑힙니다.)

### 2.6 상위 100곡 가중 무작위 선택 + 아티스트당 2곡 제한 (`TrackSelector`)

5만 곡의 `FinalScore`를 계산한 뒤, 무조건 1~20등만 자르면 요청할 때마다 똑같은 20곡만 나옵니다. 그래서 [`TrackSelector`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackSelector.kt)가 두 단계로 선택합니다.

1. **상위 100곡 후보 풀 추출 (`candidatePoolSize = 100`)**:
   - 점수가 0보다 큰 곡 중 상위 100곡을 추립니다.
2. **가중 무작위 제비뽑기 + 아티스트당 최대 2곡 (`maxPerArtist = 2`)**:
   - 상위 100곡을 **점수에 비례하는 확률(가중 무작위)** 로 섞어 위에서부터 20곡을 고릅니다. (점수가 `0.8`인 곡이 `0.4`인 곡보다 뽑힐 확률이 높지만, 매번 조합이 조금씩 달라집니다.)
   - 고르는 도중 **이미 2곡이 뽑힌 아티스트의 세 번째 곡이 나오면 건너뛰고** 다음 곡을 뽑아, 특정 가수 곡으로 도배되는 것을 막습니다.

---

## 3. 카탈로그 수집 (Ingestion)과 중단 후 이어받기 원리

추천 엔진이 50ms 안에 응답하려면, 미리 약 5만 곡의 메타데이터와 장르를 모아서 로컬 SQLite DB와 메모리에 올려 두어야 합니다. 이 작업을 담당하는 것이 [`RefreshCatalogUseCase`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/RefreshCatalogUseCase.kt)입니다.

### 3.1 수집 파이프라인 다이어그램

```mermaid
flowchart TD
    subgraph 1단계_곡_수집 ["1단계: 곡 수집 (TrackSource)"]
        A1["Apple 차트 RSS<br/>(AppleChartTrackSource)<br/>us, gb, jp, kr 각 100곡"]
        A2["iTunes Search API<br/>(ITunesArtistTrackSource)<br/>시드 아티스트 822명 × 최대 50곡 (3초 간격)"]
    end

    subgraph 2단계_병합 ["2단계: 같은 곡 병합 & 인기도 계산"]
        B1["같은 곡 판별<br/>① ISRC 일치 우선<br/>② 정규화 키(TrackKey) 일치"]
        B2["인기도 계산 (PopularityCalculator)<br/>최근 12주 차트 순위 가중합 (0~1)"]
    end

    subgraph 3단계_장르_조회 ["3단계: 장르 채우기 (장르가 빈 곡만!)"]
        C1{"DB에 이미<br/>장르가 있는가?"}
        C2["건너뜀 (Skip)<br/>⚡ 중단 후 이어받기의 핵심"]
        C3["MusicBrainz 녹음 장르 조회<br/>(MusicBrainzGenreSource)<br/>⏱️ 초당 1회 제한 (RateLimiter)"]
        C4{"MusicBrainz에서<br/>장르를 찾았는가?"}
        C5["Apple/iTunes 기본 장르로 대체"]
    end

    subgraph 4단계_저장_교체 ["4단계: 저장 및 무중단 스냅샷 교체"]
        D1[("SQLite 저장소<br/>(SqliteTrackCatalog)<br/>500곡마다 중간 저장")]
        D2["직접 지정 장르 덮어쓰기<br/>(track-genres.json)"]
        D3["새 불변 스냅샷 생성 (CatalogSnapshot)<br/>→ AtomicReference 한 번에 교체"]
    end

    A1 & A2 --> B1 --> B2 --> C1
    C1 -- "예 (이미 수집됨)" --> C2 --> D1
    C1 -- "아니오 (genres 비어 있음)" --> C3 --> C4
    C4 -- "예" --> D1
    C4 -- "아니오" --> C5 --> D1
    D1 --> D2 --> D3
```

### 3.2 단계별 핵심 원리

1. **곡 수집 (`AppleChartTrackSource` + `ITunesArtistTrackSource`)**
   - **Apple 차트 RSS**([`AppleChartTrackSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/AppleChartTrackSource.kt)): 미국(`us`), 영국(`gb`), 일본(`jp`), 한국(`kr`)의 인기 차트 곡과 순위를 가져옵니다.
   - **iTunes Search**([`ITunesArtistTrackSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/ITunesArtistTrackSource.kt)): 차트에만 의존하면 옛날 명곡이나 인디 곡이 없으므로, [`seed-artists.json`](../../../Back/app/src/main/resources/recommendation/seed-artists.json)에 정의된 시드 아티스트(822명)를 검색해 아티스트당 최대 50곡을 가져옵니다. (Apple 호출 제한을 지키기 위해 요청 사이 **3초 간격**을 둡니다.)

2. **같은 곡 병합 (`ISRC`와 `TrackKey`)**
   - 차트에서 들어온 곡과 iTunes 검색에서 들어온 곡이 같은 곡인지 어떻게 알까요?
   - **1순위 — ISRC(국제 표준 녹음 코드)**: 음원의 주민등록번호 같은 코드입니다. ISRC가 같으면 무조건 같은 곡(`isrc:USUM7...`)으로 합칩니다.
   - **2순위 — 정규화 키([`TrackKey.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/TrackKey.kt))**: ISRC가 없을 때는 곡명과 아티스트명에서 소문자 변환, `(feat. X)`, `[Remastered 2011]`, `- Live` 같은 꼬리표를 떼어낸 정규화 문자열(`"title|artist"`)이 같으면 같은 곡으로 합칩니다.

3. **장르 채우기 (`MusicBrainz` 초당 1회 → `Apple 장르` 대체 → `직접 지정` 덮어쓰기)**
   - Apple/iTunes가 주는 장르는 `"Pop"`, `"Rock"`처럼 너무 뭉뚱그려져 있어서, 먼저 **MusicBrainz**([`MusicBrainzGenreSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/musicbrainz/MusicBrainzGenreSource.kt))에 곡 녹음(Recording) 장르를 물어봐서 `"synth-pop"`, `"dream pop"`, `"shoegaze"` 같은 세밀한 장르를 받아옵니다.
   - MusicBrainz 정책상 **초당 1회 이상 호출하면 차단**되므로 [`MusicBrainzRateLimiter`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/musicbrainz/MusicBrainzRateLimiter.kt)가 호출 간 최소 1초를 강제합니다.
   - 만약 MusicBrainz에 그 곡의 장르 태그가 비어 있으면, 수집 때 받아 둔 **Apple 기본 장르**(`"Pop"` 등)로 빈자리를 채웁니다.
   - 그리고 특정 곡의 장르를 수동으로 교정하고 싶을 때는 [`track-genres.json`](../../../Back/app/src/main/resources/recommendation/track-genres.json)에 적어 두면, DB를 더럽히지 않고 **메모리 스냅샷을 만들 때 최우선으로 덮어씁니다**.

4. **⚡ 중단 후 이어서 하는 원리 (Resume Principle)**
   - 5만 곡을 초당 1회씩 조회하면 처음 한 번(초기 적재)은 약 1.5~2일이 걸립니다. 노트북을 껐다 켜도 처음부터 다시 하지 않도록 다음과 같이 설계되어 있습니다:
     1. 곡 목록을 병합할 때, 기존 SQLite DB([`SqliteTrackCatalog.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/catalog/SqliteTrackCatalog.kt))에 이미 저장된 곡의 `genres`를 그대로 유지합니다.
     2. [`RefreshCatalogUseCase.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/RefreshCatalogUseCase.kt)는 **`track.genres.isEmpty()` (장르가 아직 비어 있는 곡)만 골라서** MusicBrainz를 호출합니다.
     3. 조회 도중 **500곡(`SNAPSHOT_EVERY = 500`)마다 SQLite DB에 중간 저장**하고 메모리 스냅샷도 갱신합니다.
     4. 따라서 언제든 `Ctrl+C`로 멈췄다가 다시 실행하면, 이미 장르가 채워진 곡들은 0초 만에 건너뛰고 **아직 장르가 빈 곡부터 이어서** 조회합니다.

5. **무중단 메모리 스냅샷 교체 (`CatalogSnapshotHolder`)**
   - 백그라운드에서 수집이 도는 동안에도 사용자의 추천 요청은 멈추지 않습니다.
   - [`CatalogSnapshotHolder`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogSnapshotHolder.kt)는 `AtomicReference<CatalogSnapshot>`(스레드 안전한 포인터)로 현재 스냅샷을 들고 있습니다. 새 스냅샷 계산이 다 끝나면 포인터만 찰칵(`replace(next)`) 바꾸므로, 락(Lock) 대기 없이 즉시 새 카탈로그가 반영됩니다.

---

## 4. Swift / iOS 개발자를 위한 1:1 개념 대응표

이 프로젝트의 iOS(Tuist + RIBs + Swift 6)에서 매일 쓰던 개념이 백엔드(`Back/`)의 어떤 파일과 1:1로 대응되는지 정리한 표입니다.

| 개념 | iOS (Swift / Tuist / RIBs) | Backend (Kotlin / Gradle / Spring Boot) | 실제 백엔드 파일 예시 |
| :--- | :--- | :--- | :--- |
| **모듈 분리** | **Tuist Micro-Features**<br/>(`Interface`, `Implementation`, `App`) | **Gradle 멀티모듈** ([`settings.gradle.kts`](../../../Back/settings.gradle.kts))<br/>(`:domain`, `:infrastructure`, `:api`, `:app`) | - `:domain`: 순수 비즈니스 로직 & 인터페이스 (외부 프레임워크 import 금지)<br/>- `:infrastructure`: DB·외부 API 구현체<br/>- `:api`: HTTP 컨트롤러<br/>- `:app`: 전체 조립 및 실행 |
| **추상화 (포트)** | `public protocol TrackRecommending` | `interface TrackRecommender`<br/>(메서드가 1개면 `fun interface`) | - [`SimilarTrackRecommender.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/SimilarTrackRecommender.kt)<br/>- [`ScoringPolicy.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/ScoringPolicy.kt)<br/>- [`TrackCatalog.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/catalog/TrackCatalog.kt) |
| **구현체 (어댑터)** | `final class TrackRecommenderImpl: TrackRecommending` | `class SqliteTrackCatalog : TrackCatalog` | - [`SqliteTrackCatalog.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/catalog/SqliteTrackCatalog.kt) (SQLite 구현)<br/>- [`MusicBrainzGenreSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/musicbrainz/MusicBrainzGenreSource.kt) (MusicBrainz 구현)<br/>- [`RuleWeatherMoodMapper.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/table/RuleWeatherMoodMapper.kt) (JSON 표 구현) |
| **의존성 주입(DI) & 조립** | **RIBs `Component` + `Builder`**<br/>(생성자에서 구현체를 만들어 `Interactor`에 주입) | **`@Configuration` + `@Bean`**<br/>(`app` 모듈에서 어떤 구현체를 만들어 넣을지 결정) | - [`RecommendationConfiguration.kt`](../../../Back/app/src/main/kotlin/com/musicsearch/back/config/RecommendationConfiguration.kt)<br/>- [`CurationConfiguration.kt`](../../../Back/app/src/main/kotlin/com/musicsearch/back/config/CurationConfiguration.kt) |
| **값 타입 모델** | `struct CatalogTrack: Equatable, Hashable, Sendable` | `data class CatalogTrack(val id: String, ...)`<br/>(`val` 프로퍼티는 불변 `let`과 동일, `equals`/`hashCode`/`copy` 자동 생성) | - [`CatalogTrack.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/CatalogTrack.kt)<br/>- [`RecommendationSettings.kt`](../../../Back/domain/src/main/kotlin/com/musicsearch/back/domain/recommendation/RecommendationSettings.kt) |
| **네트워크 호출** | `URLSession.shared.data(for: request)` | Spring `RestClient`<br/>(`.get().uri(...).retrieve().body(...)`) | - [`AppleChartTrackSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/AppleChartTrackSource.kt)<br/>- [`ITunesArtistTrackSource.kt`](../../../Back/infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/apple/ITunesArtistTrackSource.kt) |
| **단위 테스트 & 대역(Mock/Fake)** | **Swift Testing** (`@Suite`, `@Test`, `#expect`) + `Mock` / `Spy` | **JUnit 5** (`@Test`, ``fun `한국어 테스트 이름`()``) + `kotlin.test` (`assertEquals`) + **인메모리 Fake 객체** | - [`CatalogSimilarTrackRecommenderTests.kt`](../../../Back/domain/src/test/kotlin/com/musicsearch/back/domain/recommendation/CatalogSimilarTrackRecommenderTests.kt) (`FakeGenreSource` 등)<br/>- [`RefreshCatalogUseCaseTests.kt`](../../../Back/domain/src/test/kotlin/com/musicsearch/back/domain/catalog/RefreshCatalogUseCaseTests.kt) (`InMemoryCatalog` 등) |

### 💡 코드 읽을 때 알아두면 좋은 Kotlin 문법 3가지

1. **`val` vs `var`** → Swift의 **`let` vs `var`** 와 완전히 같습니다. (`val`이 상수입니다.)
2. **`fun execute(title: String): SimilarTracks`** → Swift의 **`func execute(title: String) -> SimilarTracks`** 입니다.
3. **`data class`의 `.copy(genres = newGenres)`** → Swift `struct`에서 일부 프로퍼티만 바꾼 새 복사본을 만드는 헬퍼 메서드를 컴파일러가 자동 생성해 준 것입니다.

---

## 5. 이제 무엇을 확인하면 되나요? (Task 15 Step 4 안내)

추천 엔진의 **코드와 수식 구현은 모두 완료되어 테스트를 통과한 상태**입니다.
코드 밖으로 빼놓은 **데이터 표([`Back/app/src/main/resources/recommendation/`](../../../Back/app/src/main/resources/recommendation/))** 를 한 번 검토하고 승인해 주시면 초기 데이터 적재(Step 5)와 Last.fm 제거(Task 16)로 넘어갈 수 있습니다.

검토하실 문서는 **[`2026-10-25-recommendation-tables-review.md`](./2026-10-25-recommendation-tables-review.md)** 이며, 아래 3가지만 중점적으로 봐주시면 됩니다:

1. **대분류(21개)·세부장르 예외(25개)의 무드 비율 (§2, §3)**
   - 예: 발라드(`슬픔 0.8, 낭만 0.6, 차분 0.4`), 록(`신남 0.9, 어두움 0.3`) 등의 방향성이 내 직관과 맞는지?
2. **날씨 → 무드 규칙 (§4)**
   - 날씨 상태 + 기온 + 시간대가 합산(§2.3 참고)될 때 어색한 조합이 없는지?
3. **시드 아티스트 목록 (§6, 총 822명 · 해외 70%)**
   - 꼭 들어가야 하는데 빠진 대표 아티스트가 있는지?
   - *(참고: iTunes `us` 스토어를 조회하므로, 한국·일본 아티스트 중 US 스토어의 영문/로마자 표기와 이름이 다르면 곡이 안 들어올 수 있습니다. 이는 적재 후에 확인하고 보완할 수 있습니다.)*
