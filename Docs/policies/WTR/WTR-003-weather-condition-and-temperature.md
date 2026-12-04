# [WTR-003] OpenWeatherMap 8종 날씨 분류 및 온도 표기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | BFF 날씨 어댑터 (`OpenWeatherMapWeatherRepository`), iOS 뷰 (`WeatherRecommendationViewController`) | `MusicSearch-Back` (`:domain`, `:infrastructure`), `Features/WeatherRecommendation/Feature` | 2026-12-03 |

---

## 1. 정책 개요
BFF가 OpenWeatherMap 응답의 Condition ID를 **8종 도메인 상태로 분류하여 내려주고**, 온도는 **섭씨 소수 값으로 전달**하며 클라이언트가 **정수로 표기**하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| OpenWeatherMap ID | 응답 `condition` 값 | 한국어 설명 |
| :--- | :--- | :--- |
| `200 ~ 232` | `thunderstorm` | 천둥번개 / 뇌우 |
| `300 ~ 321` | `drizzle` | 이슬비 |
| `500 ~ 531` | `rain` | 비 |
| `600 ~ 622` | `snow` | 눈 |
| `701 ~ 781` | `atmosphere` | 안개 / 황사 / 미세먼지 |
| `800` | `clear` | 맑음 |
| `801 ~ 804` | `clouds` | 구름 많음 / 흐림 |
| 그 외 | `unknown` | 알 수 없음 |

| 날씨 응답 필드 | 의미 | 출처 (OpenWeatherMap) |
| :--- | :--- | :--- |
| `condition` | 위 8종 값 | `weather[0].id` 분류 |
| `temperature` | 섭씨, 소수 포함 (예: `21.37`) | `main.temp` (`units=metric`) |
| `cityName` | 도시명 | `name` |
| `description` | 날씨 설명 | `weather[0].description` |
| `iconCode` | 아이콘 코드 | `weather[0].icon` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 서버는 온도를 정수로 가공하지 않으며, **클라이언트가 `Int(temp)°`로 표기**합니다. 메인 카드 상단에 현재 도시명과 함께 표시됩니다 (예: `서울 • 21°`).
- 외부 API 호출에는 [WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md)의 **격자 좌표**를 사용합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: `weather` 배열이 비어있으면 ID 800(`clear`)으로 간주하고 `description`, `iconCode`는 빈 문자열로 응답합니다.
- **연관 정책 / 안건**:
- [WTR-004: 날씨 상태별 음악 무드 태그 매핑](./WTR-004-weather-to-mood-tag-random-mapping.md)
- [WTR-005: BFF 단일 엔드포인트 수신](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [WTR-006: 서버 Redis 캐시 및 GPS 격자화](./WTR-006-cache-policy-and-no-auto-refresh.md)
- [WTR-008: 배경 그라데이션 및 심볼](./WTR-008-background-gradient-and-symbol-effects.md)
- [COM-006: 외부 API 호출 타임아웃 및 재시도 표준](../COM/COM-006-external-api-timeout-and-retry.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `domain/src/main/kotlin/com/musicsearch/back/domain/weather/WeatherCondition.kt` (8종 분류), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/weather/OpenWeatherResponse.kt` (빈 weather 배열 처리), `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/weather/OpenWeatherMapWeatherRepository.kt` (호출, 격자 좌표 전달)
- iOS: `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherCurationDTO.swift` (`WeatherCondition(serverValue:)`가 소문자 8종 문자열을 매핑하고, 알 수 없는 값은 `unknown`)

### 주요 값 및 원문 표현식
- `Condition ID 분류: 200..232(천둥), 300..321(이슬비), 500..531(비), 600..622(눈), 701..781(안개), 800(맑음), 801..804(구름), 그 외 unknown`

### 검증 방법
- `domain WeatherConditionTests: 범위 경계값 24건 (200/232/233, 800, 801/804 등)`
- `infrastructure OpenWeatherMapWeatherRepositoryTests: 요청 파라미터, 빈 weather 배열 시 clear, 4xx/5xx/필수 필드 누락 시 도메인 에러`

### 비고
- `기존 표의 넓은 범위(200 ..< 300 등)와 코드의 정확한 범위(200...232 등)가 달라 모호했던 부분을 코드 기준으로 정정 (실제 동작 변경 없음)`
- `기존 표의 ".unknown (기본 .clear 간주)" 문구는 빈 weather 배열 예외와 혼동되어 정정`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 BFF 도입으로 개정 (분류를 서버가 수행, 응답 필드 명세 추가, 범위 표기를 코드 기준으로 정정)`
- `2026-10-17 BFF 구현 반영 (ADR-0002 구조의 실제 클래스명, 근거 코드, 검증 테스트 기입)`
- `2026-10-18 iOS BFF 연동 반영 (OpenWeatherMap 직접 분류 코드 제거, 서버 condition 문자열 매핑 근거 기입, 규칙 변경 없음)`
</details>
