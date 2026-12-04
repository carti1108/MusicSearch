# [WTR-004] 날씨 상태별 무드 결정 (규칙 표)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 날씨 → 무드 매퍼 (BFF `WeatherMoodMapper` 규칙 표 구현체) | `Back` (`:domain` 포트, `:infrastructure` 표 어댑터) | 2026-12-03 |

---

## 1. 정책 개요
날씨 상태, 기온, 시간대를 **직접 만든 규칙 표**로 무드 벡터로 바꾸는 규칙입니다. 이 무드 벡터로 카탈로그 곡을 고릅니다([REC-001](../REC/REC-001-recommendation-engine.md)). 같은 날씨·기온·시간대면 항상 같은 무드가 나옵니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **무드 계산** | 날씨 상태 무드 + 해당 기온 구간 무드 + 해당 시간대 무드의 **합**. 기온·시간대 규칙은 **음수 값**을 가질 수 있고(예: 추운 맑은 날 `energetic` 감소), 합한 뒤 **0보다 작은 무드는 0** ([REC-001-C](../REC/REC-001-recommendation-engine.md)) |
| **날씨 상태** | [WTR-003](./WTR-003-weather-condition-and-temperature.md)의 8종 모두 표에 있어야 함. 하나라도 빠지면 서버 기동 실패 |
| **기온 구간** | **5℃ 미만**, **5~15℃**, **15~25℃**, **25℃ 이상** 네 구간. 경계값은 위 구간에 속함(5℃는 5~15℃) |
| **시간대** | 새벽·아침·노을·밤 구간. 자정을 넘는 구간(예: 22:00~05:00) 허용. 시각은 서버 시간대 기준 |
| **표 위치** | 코드가 아닌 데이터 파일(`weather-mood.json`). 무드 키는 무드 표([REC-001](../REC/REC-001-recommendation-engine.md))에 정의된 것만 허용, 아니면 기동 실패 |
| **무작위성** | 무드 결정에는 무작위가 없음. 다양성은 곡 선택 단계([REC-001-D](../REC/REC-001-recommendation-engine.md))에서 |
| **LLM** | 기본값으로 쓰지 않음. 같은 인터페이스의 대체 구현체로만 추가 가능 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 영하의 겨울에 여름 분위기 곡이 나오던 문제가 기온 구간 규칙으로 사라집니다.
- 같은 날씨에서도 캐시가 만료된 뒤에는 곡 선택의 무작위성 때문에 다른 곡이 나옵니다. ([WTR-006](./WTR-006-cache-policy-and-no-auto-refresh.md))

---

## 4. 예외 및 연관 정책
- **예외 사항**: 날씨 무드가 빈 벡터이거나 맞는 곡이 없으면 추천 실패 ([WTR-007](./WTR-007-error-handling-no-fallback-curation.md))
- **연관 정책 / 안건**:
- [REC-001: 자체 추천 엔진](../REC/REC-001-recommendation-engine.md)
- [WTR-005: 추천 트랙 수신 및 보강](./WTR-005-track-fetch-and-metadata-enrichment.md)
- [OQ-WTR-003: 기온 미반영 및 랜덤 매핑](../open-questions.md) ➔ **해소**

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `Back/infrastructure/.../table/RuleWeatherMoodMapper.kt`, `Back/app/src/main/resources/recommendation/weather-mood.json`

### 주요 값 및 원문 표현식
- `기온 구간: 5℃ 미만, 5~15℃, 15~25℃, 25℃ 이상 / 시간대: 새벽·아침·노을·밤 / 무드 = 상태 + 기온 + 시간대 합, 음수 허용, 합 후 0 미만은 0`

### 검증 방법
- infrastructure `TableAdaptersTests`: 상태·기온·시간대 합, 음수 가중치 후 0 클램프, 자정 넘는 구간, 8종 누락 시 로드 실패

### 비고
- `이전 태그 풀(규칙 표 초안의 출발점): 맑음 pop·dance·summer·happy·driving / 비·이슬비 jazz·blues·lofi·piano·sad / 흐림 indie·chill·acoustic·r-n-b / 눈 acoustic·classical·warm·winter / 천둥 rock·metal·dark ambient·storm / 안개 dream pop·shoegaze·ambient·electronic / unknown pop`

### 변경 이력
- `2026-12-03 폐기: 상황별·무드 기반 추천 제거 및 아카이브 중심 컨셉 피벗 (ADR-0014)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 비고 갱신 (BFF 서버 수행 및 캐시 연동 명시)`
- `2026-10-17 천둥·안개 행 추가, "기타 / 알수없음"을 unknown으로 명확화, 적용 범위에 BFF 추가`
- `2026-10-17 BFF 구현 반영 (LastFmTagMapper 근거 코드와 검증 테스트 기입)`
- `2026-10-18 iOS WeatherTagMapper 삭제로 적용 범위에서 iOS 제외 (규칙 변경 없음)`
- `2026-10-25 태그 무작위 매핑 → 날씨 상태·기온·시간대 무드 규칙 표로 개정 (REC-001, ADR-0010, #14)`
- `2026-10-26 #14 전환 완료 (근거 코드 기입, 전환 후 적용 비고 삭제)`
- `2026-10-27 기온 구간 4개(5℃ 미만, 5~15℃, 15~25℃, 25℃ 이상), 음수 가중치 허용 후 0 클램프 (REC-001, ADR-0012)`
</details>
