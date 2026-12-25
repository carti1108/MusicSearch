# [DIG-001] 시드 트랙 기반 연쇄 유사 음악 탐색

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `폐기` | 음악 디깅 화면 (`MusicDigging`), 유사곡 API | `Features/MusicDigging`, `Back` | 2026-12-25 |

---

## 1. 정책 개요
> **폐기 (2026-12-25)**: 이 정책이 설명하는 `MusicDigging` 화면은 2026-12-12에 iOS 코드에서 지웠다. 앱이 추천 곡을 이어 보여 주는 방식도 그만두고, 사용자가 단서를 따라가는 [DIG-003](./DIG-003-clue-digging-flow.md)으로 대체한다. 아래 내용은 기록으로 남긴다.

사용자가 추천 곡 목록에서 특정 트랙을 선택하면, **해당 트랙이 새로운 기준 곡(Seed Track)으로 즉각 교체되며 무한 연쇄 탐색(Digging)을 수행**하는 정책입니다.

---

## 2. 상세 규칙 및 기준
| 사용자 인터랙션 | 시스템 처리 순서 | 비고 |
| :--- | :--- | :--- |
| **추천 캐러셀 곡 탭** | 1. 선택된 트랙으로 상단 기준 곡(Seed Track) 헤더 즉시 교체 | 헤더 곡명/가수 갱신 |
| | 2. 기존 진행 중인 추천 로딩 Task 즉시 취소 (`loadTask?.cancel()`) | 불필요한 네트워크 차단 |
| | 3. 신규 시드 트랙 기반 연관 곡 비동기 재조회 및 캐러셀 갱신. 출처는 백엔드 `GET /api/v1/curation/similar?title={곡명}&artist={아티스트}&app={음악 앱}` ([REC-001](../REC/REC-001-recommendation-engine.md)), 최대 20곡. 응답 곡은 날씨와 같은 보강 규칙([WTR-011](../WTR/WTR-011-spotify-metadata-enrichment.md))을 따른다 | 연속 디깅 경험 제공. 실패 시 [DIG-002](./DIG-002-digging-ui-texts-and-errors.md) 알럿, 대체 추천 없음 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 마음에 드는 곡을 탭할 때마다 상단 기준 곡이 바뀌며 아래 캐러셀이 새로운 추천 곡들로 역동적으로 전환됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 로딩 중 다른 곡 선택 시 이전 태스크 취소 (`loadTask?.cancel()`)
- **연관 정책 / 안건**:
- [DIG-002: 디깅 UI 문구 규정](./DIG-002-digging-ui-texts-and-errors.md)
- [REC-001: 자체 추천 엔진 (디깅 유사도·시드 해석 REC-001-G)](../REC/REC-001-recommendation-engine.md)
- [WTR-006: 디깅 캐시](../WTR/WTR-006-cache-policy-and-no-auto-refresh.md)
- [SRC-012: 트랙 선택 시 디깅 화면 라우팅](../SRC/SRC-012-track-selection-digging-routing.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/MusicDigging/Feature/Sources/MusicDiggingInteractor.swift` (시드 교체, 이전 Task 취소, 실패 알럿)
- `MusicSearch/Features/MusicDigging/Shared/Data/Sources/SimilarTracksRepositoryImpl.swift`, `SimilarTracksAPI.swift` (BFF `/api/v1/curation/similar` 호출, 서버 에러 해석)

### 주요 값 및 원문 표현식
- `해당 없음`

### 검증 방법
- `iOS SimilarTracksDataTests: 요청 경로·title·artist·app, 응답 변환, 서버 에러, 서버 주소 없음`
- `iOS FetchSimilarTracksUseCaseTests, MusicDiggingInteractorTests`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-25 유사곡 출처를 백엔드 GET /api/v1/curation/similar로 명시 (REC-001, #14)`
- `2026-10-26 응답 곡 보강 규칙(WTR-011) 연결`
- `2026-10-27 요청에 app 파라미터(SET-002)`
- `2026-10-27 iOS 전환 완료 (#7, Last.fm track.getsimilar 직접 호출 삭제)`
- `2026-12-25 폐기: MusicDigging 화면은 2026-12-12에 삭제됨(9a351ae1, #46). 추천 목록 대신 단서 디깅(DIG-003)으로 대체. 백엔드 유사곡 API(REC-001-G)는 남아 있고 처리 방식은 OQ-DIG-008 (#109, #117)`
</details>
