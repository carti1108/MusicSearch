# [WTR-003] OpenWeatherMap 8종 날씨 분류 및 온도 표기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 날씨 API 및 뷰 (`WeatherAPI`, `WeatherDTO`, `WeatherRecommendationViewController`) | `Features/WeatherRecommendation/Shared/Data` | 2026-10-15 |

---

## 1. 정책 개요
OpenWeatherMap Condition ID 응답 코드를 **도메인 엔티티 8종으로 표준 분류하고, 섭씨 정수 단위로 온도를 표기**하는 규칙을 정의합니다.

---

## 2. 상세 규칙 및 기준
| OpenWeatherMap ID 범위 | 도메인 엔티티 (`WeatherCondition`) | 한국어 설명 | 온도 표기 포맷 |
| :--- | :--- | :--- | :--- |
| `200 ..< 300` | `.thunderstorm` | 천둥번개 / 뇌우 | `\(Int(temp))°` (정수) |
| `300 ..< 400` | `.drizzle` | 이슬비 | `\(Int(temp))°` (정수) |
| `500 ..< 600` | `.rain` | 비 | `\(Int(temp))°` (정수) |
| `600 ..< 700` | `.snow` | 눈 | `\(Int(temp))°` (정수) |
| `700 ..< 800` | `.atmosphere` | 안개 / 황사 / 미세먼지 | `\(Int(temp))°` (정수) |
| `800` | `.clear` | 맑음 | `\(Int(temp))°` (정수) |
| `801 ..< 900` | `.clouds` | 구름 많음 / 흐림 | `\(Int(temp))°` (정수) |
| 그 외 | `.unknown` | 알 수 없음 (기본 `.clear` 간주) | `\(Int(temp))°` (정수) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 메인 카드 상단에 현재 도시명과 함께 정수형 온도가 깔끔하게 표시됩니다 (예: `서울 • 21°`).

---

## 4. 예외 및 연관 정책
- **예외 사항**: weather 배열이 비어있을 경우 ID 800(.clear)으로 기본 간주
- **연관 정책 / 안건**:
- [WTR-004: 날씨 상태별 음악 무드 태그 매핑](./WTR-004-weather-to-mood-tag-random-mapping.md)
- [WTR-008: 배경 그라데이션 및 심볼](./WTR-008-background-gradient-and-symbol-effects.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherAPI.swift:19-28; MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherDTO.swift:18-50`

### 주요 값 및 원문 표현식
- `Condition ID 분류: 200..232(천둥), 300..321(이슬비), 500..531(비), 600..622(눈), 701..781(안개), 800(맑음), 801..804(구름), 그 외 unknown`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
