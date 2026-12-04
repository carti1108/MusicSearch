# [WTR-009] 미사용 UI 컴포넌트 잔재 정리

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 날씨 뷰 컨트롤러 (`WeatherRecommendationViewController`) | `Features/WeatherRecommendation/Feature` | 2026-12-03 |

---

## 1. 정책 개요
과거 디자인 시안의 잔재로 남아 **빈 텍스트 상태로 오토레이아웃 마진(상단 24pt, 10pt 등)을 불필요하게 차지하고 있는 컴포넌트 정리 규정**입니다.

---

## 2. 상세 규칙 및 기준
| 미사용 컴포넌트 | 차지 중인 오토레이아웃 | 처리 권고 |
| :--- | :--- | :--- |
| `eyebrowLabel` | 상단 24pt 여백 점유 | 텍스트 바인딩 또는 뷰 계층에서 제거 |
| `heroTitleLabel` | 10pt 마진 점유 | 텍스트 바인딩 또는 뷰 계층에서 제거 |
| `heroSubtitleLabel` | 레이아웃 체인 점유 | 텍스트 바인딩 또는 뷰 계층에서 제거 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 현재는 빈 텍스트로 보이지 않으나 레이아웃 상단 공백을 유발하고 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [WTR-008: 배경 그라데이션 및 심볼](./WTR-008-background-gradient-and-symbol-effects.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Feature/Sources/Views/WeatherRecommendationViewController.swift:46-70, 334-336`

### 주요 값 및 원문 표현식
- `eyebrowLabel(상단 24pt 차지), heroTitleLabel(10pt 차지) 등 미사용`

### 검증 방법
- `없음`

### 비고
- `기획 확인 후 바인딩 또는 Dead Code 제거 필요`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
