# [WTR-004] 날씨 상태별 음악 무드 태그 무작위 매핑

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정 (개정)` | 태그 매퍼 (iOS `WeatherTagMapper`, BFF `LastFmTagMapper`) | `Features/WeatherRecommendation/Shared/Domain`, `MusicSearch-Back` (`:infrastructure`) | 2026-10-17 |

---

## 1. 정책 개요
분류된 날씨 상태에 따라 사전 정의된 4~5개 무드 태그 중 **무작위 1개(`.randomElement()`)를 선택하여 Last.fm 추천 태그로 사용하는 로직**입니다.

---

## 2. 상세 규칙 및 기준
| 날씨 상태 (`Condition`) | 매핑 후보 무드 태그 풀 (Pool) | 선택 방식 |
| :--- | :--- | :---: |
| **맑음 (`.clear`)** | `pop`, `dance`, `summer`, `happy`, `driving` | **무작위 1개 선택** (`.randomElement()`) |
| **비 (`.rain`, `.drizzle`)** | `jazz`, `blues`, `lofi`, `piano`, `sad` | **무작위 1개 선택** |
| **흐림 (`.clouds`)** | `indie`, `chill`, `acoustic`, `r-n-b` | **무작위 1개 선택** |
| **눈 (`.snow`)** | `acoustic`, `classical`, `warm`, `winter` | **무작위 1개 선택** |
| **천둥 (`.thunderstorm`)** | `rock`, `metal`, `dark ambient`, `storm` | **무작위 1개 선택** |
| **안개 (`.atmosphere`)** | `dream pop`, `shoegaze`, `ambient`, `electronic` | **무작위 1개 선택** |
| **알 수 없음 (`.unknown`)** | `pop` 고정 | 단일 태그 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 기온(-10도, 35도)이나 계절은 고려되지 않으며, 새로고침 시마다 같은 맑은 날씨라도 다른 무드 태그의 음악이 추천됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: unknown 상태는 'pop' 고정
- **연관 정책 / 안건**:
- [OQ-WTR-003: 기온 미반영 및 랜덤 매핑 검토](../open-questions.md#oq-wtr-003-날씨-장르-랜덤-매핑-및-기온계절-미반영-wtr-004)
- [WTR-005: 추천 트랙 수신 및 보강](./WTR-005-track-fetch-and-metadata-enrichment.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- iOS: `MusicSearch/Features/WeatherRecommendation/Shared/Domain/Sources/WeatherTagMapper.swift:16-42`
- BFF: `infrastructure/src/main/kotlin/com/musicsearch/back/infrastructure/lastfm/LastFmTagMapper.kt`

### 주요 값 및 원문 표현식
- `맑음: ['pop', 'dance', 'summer', 'happy', 'driving'], 비·이슬비: ['jazz', 'blues', 'lofi', 'piano', 'sad'], 흐림: ['indie', 'chill', 'acoustic', 'r-n-b'], 눈: ['acoustic', 'classical', 'warm', 'winter'], 천둥: ['rock', 'metal', 'dark ambient', 'storm'], 안개: ['dream pop', 'shoegaze', 'ambient', 'electronic'], unknown: 'pop'`

### 검증 방법
- `infrastructure LastFmTagMapperTests: 8종 날씨별로 정책 표의 풀만 사용하고 풀 전체를 사용하는지, 고정 시드에서 결과 재현`

### 비고
- `open-question OQ-WTR-003 관련 (겨울 영하 날씨에 summer 추천 등의 괴리 개선 논의 중)`
- `BFF 도입 후 이 매핑은 서버에서 수행되며, 무작위 선택은 캐시 Cache Miss 시점에만 일어남 (WTR-006 참조)`
- `초기 등록 시 WTR-003의 8종 중 천둥·안개 행이 빠져 있어 추가함. 두 풀은 iOS WeatherTagMapper의 기존 값을 채택`
- `iOS WeatherTagMapper는 이슬비·흐림·눈 풀이 이 정책과 다름. 정책 기준으로 코드 수정 예정 (carti1108/MusicSearch#1)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-16 비고 갱신 (BFF 서버 수행 및 캐시 연동 명시)`
- `2026-10-17 천둥·안개 행 추가, "기타 / 알수없음"을 unknown으로 명확화, 적용 범위에 BFF 추가`
- `2026-10-17 BFF 구현 반영 (LastFmTagMapper 근거 코드와 검증 테스트 기입)`
</details>
