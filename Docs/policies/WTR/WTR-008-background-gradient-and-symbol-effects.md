# [WTR-008] 날씨 상태별 배경 그라데이션 및 심볼 이펙트

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 날씨 뷰 컨트롤러 (`WeatherRecommendationViewController`) | `Features/WeatherRecommendation/Feature` | 2026-12-03 |

---

## 1. 정책 개요
현재 날씨 상태에 맞춰 **화면 전체 그라데이션(0.5초 전환)과 iOS 17 SF Symbols 애니메이션 효과**를 동적으로 연출합니다.

---

## 2. 상세 규칙 및 기준
| 날씨 상태 | 배경 그라데이션 컬러 테마 | SF Symbol 아이콘 | Symbol Effect 애니메이션 |
| :--- | :--- | :--- | :--- |
| **맑음 (`.clear`)** | 시원한 스카이블루 그라데이션 | `sun.max.fill` | `.pulse` (빛나는 효과) |
| **비 (`.rain`)** | 짙은 청회색 / 네이비 그라데이션 | `cloud.rain.fill` | `.variableColor` (비 내리는 효과) |
| **눈 (`.snow`)** | 포근한 파스텔 블루/화이트 | `snowflake` | `.pulse` |
| **구름 (`.clouds`)** | 차분한 모던 그레이 그라데이션 | `cloud.fill` | 정적 아이콘 |
| **천둥 (`.thunderstorm`)** | 어두운 다크 퍼플 그라데이션 | `bolt.fill` | `.bounce` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 메인 카드 상단에는 `'오늘 날씨와 어울리는 선곡 🎧'` 타이틀과 함께 감성적인 애니메이션 아이콘이 렌더링됩니다.
- 날씨 변경 시 0.5초 애니메이션으로 배경색이 자연스럽게 바뀝니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: unknown 상태는 기본 배경색 및 questionmark.circle.fill
- **연관 정책 / 안건**:
- [WTR-003: 8종 날씨 분류](./WTR-003-weather-condition-and-temperature.md)
- [CHT-006: 차트 1위 배경 블러 크로스페이드](../CHT/CHT-006-first-place-artwork-crossfade.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Feature/Sources/Views/WeatherDesignMapping.swift:12-21 (상태 → 배경, unknown은 기본 배경); MusicSearch/Features/WeatherRecommendation/Feature/Sources/Views/WeatherRecommendationViewController.swift:211-214 (0.5초 전환), 249-268 (아이콘), 270-299 (심볼 이펙트)`

### 주요 값 및 원문 표현식
- `맑음(파랑 그라데이션, sun.max.fill pulse), 비(짙은 청회색, cloud.rain.fill variableColor) 등 5종`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-25 디자인 시스템 이전에 따른 근거 코드 위치 갱신 (규칙 변경 없음)`
</details>
