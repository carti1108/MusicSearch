# [WTR-001] 위치 권한 요청 및 비동기 상태 판정

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 날씨 추천 화면 (`WeatherRecommendation`) | `Features/WeatherRecommendation` | 2026-12-03 |

---

## 1. 정책 개요
현재 위치 기반 날씨를 조회하기 위한 CoreLocation 권한 요청 흐름, 500ms 폴링 대기, iOS 17 `liveUpdates()` 스트림 및 **10초 타임아웃 규격**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 권한 상태 | 처리 동작 | 비고 |
| :--- | :--- | :--- |
| **허용 (`authorizedWhenInUse`)** | 위치 수신 스트림 즉시 개시 | 첫 번째 유효 좌표 획득 후 스트림 종료 |
| **미결정 (`notDetermined`)** | `requestWhenInUseAuthorization()` 호출 후 **500ms 간격 상태 폴링** | 시스템 팝업 사용자 응답 대기 |
| **거부/제한 (`denied`, `restricted`)** | 에러 알럿 즉시 노출 및 작업 중단 | `WeatherError.locationPermissionDenied` |
| **위치 정확도 및 타임아웃** | 정확도: **1km 단위** (`kCLLocationAccuracyKilometer`)<br/>타임아웃: **10.0초 제한** | 타임아웃 초과 시 위치 실패 간주 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 위치 권한이 거부된 경우 아래 시스템 알럿이 표시됩니다:
  > [!WARNING] **위치 권한 필요**
  > - **메시지**: `위치 권한이 필요합니다. 설정에서 권한을 허용해 주세요.`
  > - **버튼**: `확인`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-WTR-001: 위치 권한 대기 루프 타임아웃 검토](../open-questions.md#oq-wtr-001-위치-권한-미결정-시-무한-폴링-위험-wtr-001)
- [WTR-002: 위치 실패 시 Fallback 부재](./WTR-002-location-failure-no-fallback.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/LocationRepositoryImpl.swift:42-102; MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherError.swift:23-24`

### 주요 값 및 원문 표현식
- `위치 정확도 1km 단위 (`kCLLocationAccuracyKilometer`), 위치 요청 타임아웃 10.0초, 미결정 상태 대기 폴링 간격 500ms`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-WTR-001 관련 (권한 팝업 미응답 시 무한 루프 위험 검토 필요)`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
