# [WTR-006] 서버 Redis 캐시, GPS 격자화 및 갱신 주기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | BFF `CurateMusicForWeatherUseCase`, `FindSimilarTracksUseCase`, 캐시 포트 `CurationCache`·`SimilarTracksCache`, Redis 어댑터 `RedisCurationCache`·`RedisSimilarTracksCache`, iOS `WeatherRecommendationInteractor` | `MusicSearch-Back` (`:domain`, `:infrastructure`), `Features/WeatherRecommendation/Feature` | 2026-12-03 |

---

## 1. 정책 개요
BFF가 **위경도를 소수점 2자리 격자로 묶어 추천 결과를 Redis에 30분간 캐싱**하는 규칙과, iOS 화면의 인메모리 유지 및 당겨서 새로고침 규칙을 함께 정의합니다. 같은 생활권의 요청이 외부 API를 반복 호출하지 않도록 방어하고 응답 속도를 확보하는 것이 목적입니다. 캐시는 성능용 장치이므로 **Redis가 없어도 추천은 정상으로 동작**해야 합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 | 갱신 트리거 / 비고 |
| :--- | :--- | :--- |
| **서버 Redis 캐시** | 키 **`curation:weather:v3:{app}:{lat}:{lon}`** (격자화된 값, `app`은 [SET-002](../SET/SET-002-music-app-selection.md)), 값은 날씨 요약 + 정제·보강된 곡 목록(JSON), **TTL 30분** | TTL 만료 후 첫 요청이 Cache Miss가 되어 외부 API 호출로 재생성 |
| **키 형식 버전** | 캐시 값의 모양이 바뀌면 키의 버전을 올린다. 현재 날씨 **`v3`**(`v2`에서 앱과 `link` 추가), 디깅 **`v2`**(`v1`에서 같은 변경) | 옛 값은 읽지 않고 TTL로 사라지게 둔다 |
| **보강 0곡 결과의 TTL** | 고른 앱에 보강 어댑터가 있는데 **한 곡도 보강되지 않은 결과**는 TTL **5분**. 어댑터가 없거나 꺼진 앱은 30분 ([WTR-011](./WTR-011-spotify-metadata-enrichment.md)) | Spotify 장애 복구 후 빠르게 앨범 아트가 채워지도록 |
| **캐시하지 않는 경우** | 날씨·곡 조회 실패, 정제 후 0곡 등 **에러로 끝난 요청** ([WTR-007](./WTR-007-error-handling-no-fallback-curation.md), [WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md)) | 다음 요청에서 다시 시도 |
| **Redis 장애 시** | 캐시를 건너뛰고 외부 API로 **정상 응답** (fail-open). 조회 실패는 Cache Miss로, 저장 실패는 무시하고 경고 로그만 남김 | 장애 동안은 매 요청이 외부 API를 호출 |
| **Redis 명령 타임아웃** | **0.5초** | Redis가 느려져도 응답 전체가 같이 느려지지 않게 |
| **디깅 캐시 (서버)** | 키 **`curation:similar:v2:{app}:{정규화 시드 키}`** ([WTR-010](./WTR-010-lastfm-track-normalization-and-identity.md) 정규화 키), 값은 시드 곡명·아티스트 + 보강된 곡 목록. TTL·보강 0곡 5분·실패 미저장·fail-open·0.5초 타임아웃은 **날씨 캐시와 같음**. 시드 해석 실패와 0곡은 저장하지 않음 | 표기만 다른 같은 시드(`Song (feat. X)`, `song`)는 같은 캐시를 탐 |
| **카탈로그 교체와 캐시** | 주간 수집으로 카탈로그가 바뀌어도 Redis는 지우지 않음 | 최대 30분 뒤 새 카탈로그 결과로 바뀜 |
| **GPS 격자화** | 위경도를 **소수점 2자리(약 1.1km)** 로 `HALF_UP` 반올림하여 키 생성 (예: `37.5665 ➔ 37.57`). 격자화된 좌표는 캐시 키뿐 아니라 **OpenWeatherMap 등 외부 API 호출에도 사용** (같은 키는 항상 같은 결과, 정밀 위치를 제3자에 전달하지 않음) | 요청마다 적용 |
| **격자 반올림 세부** | 입력값을 **십진 표기 문자열 기준**으로 반올림 (`37.565 ➔ 37.57`). `HALF_UP`은 **0에서 먼 쪽**으로, 음수도 대칭 (`-37.565 ➔ -37.57`) | 부동소수점 오차(`37.56499...`)로 결과가 달라지지 않게 |
| **키 표기** | 항상 소수점 **2자리** (`37.5 ➔ 37.50`). `-0.00`은 `0.00`으로 통일 | 같은 격자가 서로 다른 키가 되지 않게 |
| **위경도 입력 검증** | 위도 `-90 ~ 90`, 경도 `-180 ~ 180` (경계 포함). **`NaN`, 무한대도 위반**으로 봄. 키 생성 이전에 검증 | 위반 시 캐시 조회 없이 `400` 응답 |
| **화면 메모리 캐시 (iOS, 유지)** | `currentTracks`가 있으면 화면 재진입 시 BFF 재호출 생략 | 당겨서 새로고침 (Pull-to-Refresh) 시에만 BFF 재호출 |
| **클라이언트 자동 갱신 주기 (iOS, 유지)** | **없음 (0분)** | 앱 백그라운드 복귀나 시간 경과에 따른 자동 갱신 없음 |
| **클라이언트 네트워크 API 캐시 (iOS, 폐기 완료)** | 날씨 요청은 캐시 정책 `.none` (서버가 30분 캐시하므로 이중 캐시 방지). 날씨 경로의 WeatherAPI `.memory` / LastFMAPI `.disk` 직접 호출은 제거됨 | 검색·차트·디깅의 LastFMAPI `.disk`는 미이관 경로라 유지 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 탭을 다른 곳으로 이동했다가 다시 날씨 탭으로 돌아와도 이전 추천 곡들이 즉시 노출됩니다. (기존 동작 유지)
- 사용자가 화면을 아래로 당겨 새로고침하면 BFF를 다시 호출하지만, **서버 캐시가 살아있는 30분 동안은 동일한 곡이 반환**됩니다.
- 같은 격자에서 캐시가 만료된 뒤의 첫 요청에서만 [REC-001-D](../REC/REC-001-recommendation-engine.md)의 곡 무작위 선택이 다시 일어나 새로운 곡이 추천됩니다.
- 캐시 유효 시간 동안 실제 날씨가 바뀌어도 추천 결과에는 반영되지 않습니다. (허용된 트레이드오프)
- Redis가 내려가도 추천은 정상으로 나오며, 그동안은 매 요청이 외부 API를 호출해 응답이 느려질 수 있습니다.
- Spotify 장애로 앨범 아트가 하나도 없는 결과는 5분 뒤에 다시 만들어지므로, Spotify가 복구되면 곧 아트가 채워집니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 위경도 범위 위반(`NaN`, 무한대 포함) 요청은 캐시를 거치지 않고 `400`으로 즉시 거부합니다.
- **알려진 한계**: 같은 격자에 동시 요청이 몰려 Cache Miss가 겹치면 외부 API가 중복 호출될 수 있습니다. (캐시 스탬피드, ADR-0001 참조)
- **알려진 한계**: Redis 장애 동안은 외부 API 호출이 늘어 호출 한도에 가까워질 수 있습니다.
- **연관 정책 / 안건**:
- [WTR-004: 날씨 태그 매핑](./WTR-004-weather-to-mood-tag-random-mapping.md)
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-011: Spotify 메타데이터 보강 규칙](./WTR-011-spotify-metadata-enrichment.md)
- [CHT-002: 세그먼트 캐시 정책](../CHT/CHT-002-segment-cache-and-scroll-restore.md)
- [ADR-0001: BFF 서버 및 Redis 캐시 계층 채택](../../adr/ADR-0001-bff-and-redis-cache.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `domain/src/main/kotlin/com/musicsearch/back/domain/curation/GridCoordinate.kt` (검증, 격자화, 키 표기), `domain/src/main/kotlin/com/musicsearch/back/domain/curation/CurateMusicForWeatherUseCase.kt` (Hit/Miss, 실패 미저장, TTL 30분·5분), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/cache/RedisCurationCache.kt` (키 v3·앱, fail-open), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/cache/CachedCurationV3.kt` (캐시 값 v3 모양), `RedisSimilarTracksCache.kt`·`CachedSimilarTracksV2.kt` (디깅 키 v2·앱), `app/src/main/resources/application.yml` (Redis 명령·연결 타임아웃 0.5초)
- 유지되는 기존 iOS 코드: `MusicSearch/Features/WeatherRecommendation/Feature/Sources/WeatherRecommendationInteractor.swift:56-101`
- iOS: `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherAPI.swift` (`cachePolicy`가 `.none`)

### 주요 값 및 원문 표현식
- `TTL 30분(보강 0곡이면 5분), 키 curation:weather:v3:{app}:{lat}:{lon}, 소수점 2자리 HALF_UP(십진 문자열 기준, 0에서 먼 쪽), 키 표기 2자리 고정, Redis 명령 타임아웃 0.5초, fail-open, 클라이언트 자동 갱신 주기: 없음 (0분)`

### 검증 방법
- `domain GridCoordinateTests: .5 반올림, 음수 대칭, -0.00 통일, 2자리 표기, 위경도 경계, 범위 밖, NaN·무한대`
- `domain CurateMusicForWeatherUseCaseTests: Miss 시 격자 좌표로 조회·20곡·보강·30분 저장, Hit 시 외부 호출 없음, 날씨·추천 실패 시 미저장, 보강 0곡 5분, 잘못된 좌표는 캐시도 거치지 않음`
- `infrastructure RedisCurationCacheTests: v2 키와 TTL로 저장 후 같은 값 복원, Redis 조회·저장 실패와 깨진 값은 예외 없이 Miss·무시`
- `app RedisFailOpenTests: 연결할 수 없는 Redis에서도 조회 Miss·저장 무시가 약 0.6초 안에 끝남`
- `app CurationCacheIntegrationTests (진짜 Redis 컨테이너, Testcontainers): 첫 요청은 v2 키로 TTL 30분 저장 후 같은 격자의 다음 요청은 외부 호출 없이 같은 응답, 다른 격자는 따로 저장, 보강 0곡이면 TTL 5분, 날씨 실패는 502이고 저장 없음, 깨진 값은 Miss로 보고 덮어씀, 옛 v1 키는 읽지 않음`
- `실제 키로 서버를 호출한 수동 확인 (2026-10-17): 1차 2.38초, 같은 격자의 2차 0.02초로 응답 동일, Redis TTL 약 30분`

### 비고
- `날씨 캐시 키는 자체 엔진 전환 뒤에도 값 모양이 그대로라 v2 유지 (전환 직후 최대 30분은 Last.fm 결과가 남을 수 있었음)`
- `당겨서 새로고침 시 캐시를 무시하는 refresh 파라미터는 현재 범위에서 제외 (ADR-0001 향후 과제)`
- `날씨 캐시를 추천 캐시와 분리하는 2단계 캐싱은 현재 범위에서 제외 (ADR-0001 참조)`
- `기존 키 형식(v1 없음)은 구현 전이라 이전에 저장된 값이 없음`
- `Redis 클라이언트(Lettuce)의 연결 타임아웃 기본값은 10초라서, 명령 타임아웃과 함께 연결 타임아웃도 0.5초로 줄임`
- `보강 0곡 판단은 "보강 결과가 원본과 달라진 곡이 없음"으로 한다 (도메인이 특정 소스의 필드에 의존하지 않도록)`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 BFF 도입으로 개정 (서버 Redis 30분 TTL 및 GPS 격자화 추가, 클라이언트 네트워크 캐시 폐기)`
- `2026-10-16 격자 좌표를 외부 API 호출에도 사용하도록 명시`
- `2026-10-17 격자 반올림 세부와 키 표기 명확화, 키 형식 버전(v1), Redis 장애 시 fail-open과 명령 타임아웃 0.5초, 보강 0곡 결과 TTL 5분, 적용 범위를 ADR-0002 구조로 갱신`
- `2026-10-17 BFF 구현 반영 (근거 코드와 검증 테스트 기입, 연결 타임아웃도 0.5초로 둠)`
- `2026-10-17 캐시 키 v1 -> v2 (곡에 spotifyUrl 추가로 캐시 값 모양 변경)`
- `2026-10-18 통합 테스트 검증 방법 기입, 테스트 설명의 키 표기를 v2로 정정`
- `2026-10-17 BFF 구현 반영 (CachedCurationV2, 키 v2)`
- `2026-10-18 iOS BFF 연동 반영 (날씨 요청 캐시 정책 .none, 날씨 경로의 클라이언트 API 캐시 폐기 완료)`
- `2026-10-25 디깅 캐시 규칙(curation:similar:v1) 추가, 캐시 만료 후 무작위성을 곡 선택 단계로 정정 (REC-001, #14)`
- `2026-10-27 키에 음악 앱 추가(날씨 v3, 디깅 v2), 보강 0곡 5분은 어댑터가 있는 앱만 (SET-002, ADR-0013)`
- `2026-10-26 #14 전환 완료 (디깅 캐시·곡 무작위 선택 적용)`
</details>
