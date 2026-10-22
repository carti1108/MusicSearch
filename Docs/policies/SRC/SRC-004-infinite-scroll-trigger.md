# [SRC-004] 무한 스크롤 트리거 및 오프셋 계산

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색 화면 스크롤 (`TrackSearchViewController`) | `Features/TrackSearch/Feature` | 2026-10-15 |

---

## 1. 정책 개요
사용자가 리스트 하단에 도달하기 전 매끄러운 연속 탐색을 제공하기 위해 **뷰포트 높이 2배 지점에서 선제적으로 다음 페이지를 호출**합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 트리거 판정 기준 | 비고 |
| :--- | :--- | :--- |
| **트리거 시점** | `offsetY > contentHeight - (viewportHeight * 2)` | 바닥 도달 전 선제 호출 |
| **요청 가드 (Guard)** | `isLoading == false` 이고 `currentCount < totalResults` | 중복 요청 및 초과 요청 방지 |
| **다음 오프셋 계산** | `currentOffset = currentOffset + 20` | 20건 단위 누적 오프셋 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자가 스크롤을 내릴 때 끊김 없이 다음 20곡이 아래에 추가됩니다.
- 이미 마지막 결과에 도달했거나 현재 로딩 중일 때는 추가 네트워크 요청이 발생하지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 로딩 중이거나 전체 결과 수에 도달한 경우 추가 요청 차단
- **연관 정책 / 안건**:
- [SRC-003: 1회 검색 페이징 크기](./SRC-003-search-pagination-limit.md)
- [SRC-010: 추가 로드 실패 무음 처리](./SRC-010-silent-failure-on-loadmore.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:227-235; MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:78-80, 159-166`

### 주요 값 및 원문 표현식
- `트리거 조건 offsetY > contentHeight - (height * 2), 다음 오프셋 currentOffset + 20`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-SRC-004 관련`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
