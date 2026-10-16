# [SRC-010] 무한 스크롤 추가 로드(loadMore) 실패 시 무음 처리

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색 인터랙터 (`TrackSearchInteractor`) | `Features/TrackSearch/Feature` | 2026-10-15 |

---

## 1. 정책 개요
최초 검색 실패 시에는 사용자에게 알럿을 띄우지만, **스크롤 중 발생하는 추가 페이지 조회 실패 시에는 사용자 경험을 해치지 않도록 팝업 없이 로깅 후 무음 처리(Silent Failure)**합니다.

---

## 2. 상세 규칙 및 기준
| 에러 발생 시점 | 사용자 피드백 동작 | 로깅 및 후속 처리 |
| :--- | :--- | :--- |
| **최초 검색 실패** | **에러 알럿 팝업 노출** (`SRC-009`) | 화면 초기화 |
| **추가 스크롤(loadMore) 실패** | **무음 처리 (알럿 없음)** | 내부 에러 로깅 후 현재까지의 목록 유지 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 스크롤 중 일시적인 네트워크 장애로 다음 20곡을 못 가져오더라도 팝업으로 흐름을 끊지 않습니다.
- 사용자는 현재까지 로드된 곡들을 계속 탐색할 수 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-SRC-004: 추가 로드 실패 시 재시도 토스트 검토](../open-questions.md#oq-src-004-무한-스크롤loadmore-실패-시-무음-처리-src-010)
- [SRC-004: 무한 스크롤 트리거](./SRC-004-infinite-scroll-trigger.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:195-199`

### 주요 값 및 원문 표현식
- `catch { Logger(...).error('loadMore failed: \(error.localizedDescription)') return }`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-SRC-004 관련 (재시도 유도 토스트나 인디케이터 추가 검토 중)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
