# [WTR-007] 에러 발생 시 사용자 안내 및 대체 추천 부재

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 날씨 인터랙터 및 뷰 (`WeatherRecommendationInteractor`, `WeatherRecommendationViewController`) | `Features/WeatherRecommendation/Feature` | 2026-12-03 |

---

## 1. 정책 개요
날씨 API나 네트워크 장애 발생 시 **대체 큐레이션(Top 50 등) 없이 빈 화면으로 차단되고 시스템 에러 알럿만 표시**되는 현재 규정을 기술합니다.

---

## 2. 상세 규칙 및 기준
| 에러 상황 | 대체 추천 제공 여부 | UI 노출 동작 |
| :--- | :---: | :--- |
| **날씨 API 장애** | **미제공 (`tracks = []`)** | 에러 알럿 노출 후 빈 화면 유지 |
| **네트워크 단절** | **미제공 (`tracks = []`)** | 재시도 버튼 바인딩된 에러 알럿 노출 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 에러 발생 시 아래 알럿이 뜹니다:
  > [!WARNING] **추천 로드 실패**
  > - **타이틀**: `오류`
  > - **메시지**: `날씨 추천을 불러오지 못했습니다.` (또는 세부 사유)
  > - **버튼**: `[재시도]`, `[취소]`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **BFF 연동 후**: 앱은 서버의 에러 본문([COM-008](../COM/COM-008-bff-api-error-response.md))의 `code`를 받아 기존 알럿으로 표시합니다. 문구는 서버의 기본 `message`를 쓰되 앱이 덮어쓸 수 있으며, 502·500은 [재시도] 버튼을 붙입니다.
- **연관 정책 / 안건**:
- [OQ-WTR-005: 에러 시 대체 플레이리스트 검토](../open-questions.md#oq-wtr-005-에러-시-대체-플레이리스트-부재-wtr-007)
- [COM-002: 전역 에러 알럿 표준](../COM/COM-002-global-error-presentation-standard.md)
- [COM-008: BFF API 에러 응답 규격](../COM/COM-008-bff-api-error-response.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherError.swift` (`.server(code:message:)`가 서버 `message`를 그대로 표시), `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/WeatherCurationRepositoryImpl.swift` (`mapError`가 `{code, message}` 본문을 해석), `MusicSearch/Features/WeatherRecommendation/Feature/Sources/WeatherRecommendationInteractor.swift:91-99`

### 주요 값 및 원문 표현식
- `대체 추천 데이터: 없음 (tracks = [])`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-WTR-005 관련 (일시 장애 시 탑 차트 등 대체 큐레이션 노출 제안 검토 중)`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-17 BFF 연동 후 서버 에러 코드(COM-008) 표시 규칙 추가`
- `2026-10-18 iOS BFF 연동 반영 (서버 message 표시 근거 코드 기입, 400 계열은 재시도 버튼 제외를 코드에 반영, 규칙 변경 없음)`
</details>
