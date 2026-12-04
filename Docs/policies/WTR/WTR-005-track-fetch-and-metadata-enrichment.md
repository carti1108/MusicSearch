# [WTR-005] BFF 단일 엔드포인트를 통한 추천 트랙 수신 (20곡 정제)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | BFF `WeatherCurationController`, `CurateMusicForWeatherUseCase`, iOS `WeatherCurationRepositoryImpl` | `MusicSearch-Back`, `Features/WeatherRecommendation/Shared/Data` | 2026-12-03 |

---

## 1. 정책 개요
클라이언트가 위경도를 BFF에 **단 1회** 전달하면, 서버가 날씨 조회 ➔ 무드 결정 ➔ 자체 카탈로그 추천 ➔ Spotify 메타데이터 보강을 모두 수행하여 **정제된 20곡**을 단일 응답으로 반환하는 정책입니다. 기존의 "클라이언트가 Last.fm 50곡을 받아 Spotify를 직접 병렬 호출"하던 방식을 대체합니다.

---

## 2. 상세 규칙 및 기준
| 파이프라인 단계 | 수행 주체 | 규격 및 제약 |
| :--- | :--- | :--- |
| **1단계: 요청** | iOS ➔ BFF | `GET /api/v1/curation/weather?lat={위도}&lon={경도}&app={음악 앱}` **1회 호출** (`app`은 [SET-002](../SET/SET-002-music-app-selection.md), 생략 시 `spotify`) |
| **2단계: 날씨 조회 및 무드 결정** | BFF ➔ OpenWeatherMap | [WTR-003](./WTR-003-weather-condition-and-temperature.md) 8종 분류, [WTR-004](./WTR-004-weather-to-mood-tag-random-mapping.md) 무드 규칙 표를 서버에서 수행 |
| **3단계: 카탈로그 추천** | BFF 내부 추천 엔진 | 자체 카탈로그에서 [REC-001](../REC/REC-001-recommendation-engine.md) 규칙으로 **최대 20곡** 선택, 식별자는 [WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md) |
| **4단계: 이미지·링크 보강** | BFF ➔ 고른 앱의 어댑터 (Spotify Web API 등) | **추천 20곡을 그대로 보강**(못 찾은 곡도 남음), 링크 없는 곡은 검색 링크. [WTR-011](./WTR-011-spotify-metadata-enrichment.md) 규칙 적용 (Spotify는 첫 결과 채택·0건이면 꼬리 뗀 재검색, 8개 병렬, 3초 상한) |
| **5단계: 응답** | BFF ➔ iOS | 날씨 요약(`condition`, `temperature`, `cityName`, `description`, `iconCode`: [WTR-003](./WTR-003-weather-condition-and-temperature.md) 정의) + 정제된 **20곡** JSON (iOS `Track` 엔티티와 1:1 호환, 곡 세부 필드는 API 명세 단계에서 확정) |

### 요청과 응답 스키마
**요청**: `GET /api/v1/curation/weather?lat={위도}&lon={경도}&app={음악 앱}` (`lat`, `lon` 필수, 숫자. `app` 선택, `spotify`·`apple-music`, 기본 `spotify`)

**성공 응답** `200`
```json
{
  "weather": {
    "condition": "rain", "temperature": 12.34, "cityName": "Seoul",
    "description": "light rain", "iconCode": "10d"
  },
  "tracks": [{
    "id": "5c9e...", "mbid": null, "title": "Song", "artist": "Artist",
    "imageUrl": "https://...", "thumbnailUrl": "https://...",
    "albumTitle": "Album", "albumType": "single",
    "releaseDate": "2021-05",
    "link": { "url": "https://open.spotify.com/track/...", "kind": "track" }
  }]
}
```

| 필드 | 타입 | null | 비고 |
| :--- | :--- | :---: | :--- |
| `weather.*` | 객체 | 아니오 | [WTR-003](./WTR-003-weather-condition-and-temperature.md) 정의. `condition`은 소문자 8종 |
| `tracks` | 배열 | 아니오 | **1~20곡** (0곡이면 에러, [WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md)), 순서 유지 |
| `id`, `title`, `artist` | 문자열 | 아니오 | [WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md) |
| `mbid` | 문자열 | 예 | |
| `imageUrl`, `thumbnailUrl` | 문자열 | 예 | [WTR-011](./WTR-011-spotify-metadata-enrichment.md) (고른 앱의 어댑터 값, 없으면 null → 앱 플레이스홀더) |
| `albumTitle`, `albumType` | 문자열 | 예 | [WTR-011](./WTR-011-spotify-metadata-enrichment.md) |
| `releaseDate` | 문자열 | 예 | **ISO 8601 축약 날짜 그대로**: `yyyy`, `yyyy-MM`, `yyyy-MM-dd`. 앱이 세 형식을 모두 파싱 |
| `link.url` | 문자열 | 아니오 | 고른 앱에서 열 주소 ([WTR-011](./WTR-011-spotify-metadata-enrichment.md)) |
| `link.kind` | 문자열 | 아니오 | `track`(곡 화면) 또는 `search`(검색 화면) |

**공통 규칙**: 필드 이름은 camelCase, 값이 없으면 **생략하지 않고 `null`**, `moodTag`는 포함하지 않음. 실패 응답은 [COM-008](../COM/COM-008-bff-api-error-response.md).

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자가 보는 화면 흐름은 기존과 동일하며, 앱은 OpenWeatherMap·Spotify 등 외부 API를 **직접 호출하지 않습니다**.
- 같은 격자(약 1.1km)의 재요청은 외부 API 호출 없이 캐시에서 즉시 응답합니다. ([WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md))
- 응답 곡 수가 50곡에서 20곡으로 줄어, 캐러셀이 소비하는 분량(10~20곡)에 맞춰 초기 부하가 감소합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 이미지를 찾지 못한 곡도 응답에 남고 이미지만 null입니다 ([WTR-011](./WTR-011-spotify-metadata-enrichment.md)).
- **예외 사항**: 날씨 API 장애나 추천 실패(카탈로그 비어 있음, 0곡) 시 서버는 표준 에러 응답을 반환하며 대체 추천은 제공하지 않습니다. ([WTR-007](./WTR-007-error-handling-no-fallback-curation.md) 승계)
- **연관 정책 / 안건**:
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [REC-001: 자체 추천 엔진](../REC/REC-001-recommendation-engine.md)
- [WTR-010: 추천 곡 식별자 규칙](./WTR-010-lastfm-track-normalization-and-identity.md)
- [WTR-011: Spotify 메타데이터 보강 규칙](./WTR-011-spotify-metadata-enrichment.md)
- [COM-007: 서버 Spotify 앱 토큰 관리](../COM/COM-007-server-spotify-token-management.md)
- [COM-008: BFF API 에러 응답 규격](../COM/COM-008-bff-api-error-response.md)
- [COM-005: 외부 API 자격증명 서버 은닉](../COM/COM-005-external-api-credential-hiding.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](../COM/COM-006-external-api-timeout-and-retry.md)
- [SRC-006: 메타데이터 보강 동시성](../SRC/SRC-006-metadata-enrichment-concurrency.md)
- [ADR-0001: BFF 서버 및 Redis 캐시 계층 채택](../../adr/ADR-0001-bff-and-redis-cache.md)
- [OQ-WTR-004: 50곡 전량 보강 부하](../open-questions.md) ➔ **해소** (50곡 → 20곡 정제)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF 파이프라인: `domain/src/main/kotlin/com/musicsearch/back/domain/curation/CurateMusicForWeatherUseCase.kt` (날씨 → 추천 20곡 → 보강 순서), 각 단계 어댑터는 WTR-003, WTR-010, WTR-011 참조
- 엔드포인트와 응답 스키마: `api/src/main/kotlin/com/musicsearch/back/api/curation/WeatherCurationController.kt`, `api/src/main/kotlin/com/musicsearch/back/api/curation/WeatherCurationResponse.kt` (도메인과 분리된 응답 DTO)
- iOS 날씨 경로: `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherCurationRepositoryImpl.swift` (BFF 1회 호출, 요청마다 고른 앱을 `app`으로, 서버 에러 본문 해석), `MusicSearch/Core/Infrastructure/BFF/CuratedTrackDTO.swift` (곡·`link` 변환, null 필드는 옵셔널, 발매일은 `ReleaseDateParser`로 세 형식 파싱, 모르는 `kind`는 링크 없음), `MusicSearch/Core/Domain/UseCases/FetchTrackDeepLinkUseCase.swift` (`link`가 있으면 재검색 없이 사용)
- 미이관 기존 iOS 코드 (검색·차트 경로): `MusicSearch/Features/TrackSearch/Shared/Data/Sources/TrackRepositoryImpl.swift`, `MusicSearch/Features/TrackSearch/Shared/Domain/Sources/EnrichTracksUseCaseImpl.swift`

### 주요 값 및 원문 표현식
- `엔드포인트: GET /api/v1/curation/weather?lat=&lon=&app=, 추천 최대 20곡, 메타데이터 보강 최대 동시 요청 수 8개`

### 검증 방법
- `api WeatherCurationApiTests: 성공 응답을 스키마와 엄격 비교(null 명시, moodTag 미포함, 곡 순서), 외부 호출에 격자 좌표 사용`
- `BFF 단위/통합 테스트 (Phase 6): 응답 곡 수 20건, Spotify 보강 실패 시 원본 유지`

### 비고
- `날씨 추천 경로의 iOS 직접 호출 코드는 제거됨. 검색·차트 경로의 TrackRepositoryImpl Last.fm/Spotify 직접 호출은 이관 전까지 유지 (디깅은 #7에서 BFF로 이관) (OQ-COM-001)`
- `요청 파라미터 검증 규칙(위경도 범위)은 WTR-006 참조`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 BFF 도입으로 개정 (클라이언트 직접 호출 50곡 → BFF 단일 엔드포인트 20곡)`
- `2026-10-16 날씨 요약 응답 필드를 WTR-003 정의로 명확화, COM-006 연관 추가`
- `2026-10-16 Last.fm 수신 곡 정제(WTR-010) 연결, 곡 이미지는 Spotify 우선으로 명시`
- `2026-10-17 Spotify 보강 규칙(WTR-011)과 서버 토큰 관리(COM-007) 연결`
- `2026-10-17 파이프라인 UseCase 구현 반영 (엔드포인트는 Phase 5)`
- `2026-10-17 요청과 응답 스키마 명시 (camelCase, null 명시, releaseDate ISO 8601 축약 그대로, spotifyUrl 추가, moodTag 제외, 실패는 COM-008)`
- `2026-10-17 BFF 구현 반영 (컨트롤러와 응답 DTO 근거 코드, 스키마 엄격 비교 테스트 기입)`
- `2026-10-18 iOS 날씨 경로 BFF 연동 반영 (iOS 근거 코드 기입, 날씨 경로 직접 호출 제거, 규칙 변경 없음)`
- `2026-10-25 3단계를 Last.fm 조회 → 자체 카탈로그 추천으로 개정, 이미지 폴백에서 Last.fm 제거 (REC-001, ADR-0010, #14)`
- `2026-10-26 #14 전환 완료 (전환 후 적용 비고 삭제)`
- `2026-10-26 4단계를 후보 30곡 보강 → 보강된 곡 중 최대 20곡으로 (WTR-011)`
- `2026-10-27 app 파라미터(SET-002), 4단계를 추천 20곡 그대로 보강으로(못 찾은 곡 유지), 응답에 link{url, kind} 추가, spotifyUrl은 전환용 (ADR-0013)`
- `2026-10-27 iOS가 link로 전환, 응답에서 spotifyUrl 삭제, iOS 근거 코드 갱신 (디깅 BFF 이관 #7)`
</details>
