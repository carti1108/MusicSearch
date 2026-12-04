# [WTR-002] 위치 정보 실패 시 Fallback 부재

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 위치 저장소 및 날씨 추천 (`LocationRepositoryImpl`, `FetchMusicForWeatherUseCaseImpl`) | `Features/WeatherRecommendation/Shared/Data` | 2026-12-03 |

---

## 1. 정책 개요
위치 권한 거부나 GPS 수신 장애 발생 시, **대체 기본 도시(예: 서울 시청 좌표)나 과거 캐시 위치로 우회하는 폴백 없이 즉시 에러로 차단**되는 현재 정책을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 상황 | Fallback 제공 여부 | 시스템 동작 |
| :--- | :---: | :--- |
| **GPS 권한 거부** | **미제공 (nil)** | 날씨 추천 진입 차단 및 설정 유도 알럿 |
| **GPS 신호 수신 실패 / 타임아웃** | **미제공 (nil)** | 에러 화면 전환 및 재시도 버튼 노출 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 위치 실패 시 아래 알럿이 표시되며 추천 트랙이 전혀 노출되지 않습니다:
  > **에러 문구**: `현재 위치를 찾을 수 없습니다. GPS 설정을 확인해 주세요.`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-WTR-002: 기본 도시 Fallback 도입 검토](../open-questions.md#oq-wtr-002-위치-권한-거부-시-기본-도시-fallback-부재-wtr-002)
- [WTR-007: 에러 발생 시 사용자 안내](./WTR-007-error-handling-no-fallback-curation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/WeatherRecommendation/Shared/Data/Sources/LocationRepositoryImpl.swift:50-63; MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherError.swift:25-26`

### 주요 값 및 원문 표현식
- `기본 Fallback 좌표: 없음 (nil), 기본 Fallback 도시: 없음 (nil)`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-WTR-002 관련 (이탈률 방지를 위해 기본 도시 추천 도입 검토 중)`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-18 위치 실패 시 BFF를 호출하지 않고 에러를 전달하도록 UseCase 이름을 FetchMusicForWeatherUseCaseImpl로 정정 (규칙 변경 없음)`
</details>
