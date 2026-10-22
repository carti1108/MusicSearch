# [SRC-003] 1회 검색 페이징 크기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색 API 연동 (`SearchTracksUseCase`) | `Features/TrackSearch/Shared/Domain` | 2026-10-15 |

---

## 1. 정책 개요
네트워크 대역폭과 첫 페이지 렌더링 성능 최적화를 위해 **1회 검색 요청 시 가져올 트랙 개수를 20건으로 고정**합니다.

---

## 2. 상세 규칙 및 기준
| 페이징 파라미터 | 설정값 | 비고 |
| :--- | :---: | :--- |
| **페이지 당 수량 (`limit`)** | **20건** | 초기 로드 및 추가 페이징(loadMore) 공통 적용 |
| **시작 오프셋 (`offset`)** | **0** | 최초 검색 시 0번 인덱스부터 시작 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 사용자가 검색어를 입력하면 최초 20곡이 리스트에 렌더링됩니다.
- 스크롤을 내려 다음 페이지 요청이 발생할 때마다 20건씩 추가로 호출됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [SRC-004: 무한 스크롤 트리거](./SRC-004-infinite-scroll-trigger.md)
- [SRC-007: Last.fm 페이징 변환](./SRC-007-lastfm-pagination-dummy-filter.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/TrackSearchInteractor.swift:45, 123, 170; MusicSearch/Features/TrackSearch/Shared/Domain/Sources/SearchTracksUseCaseImpl.swift:37, 59`

### 주요 값 및 원문 표현식
- `limit = 20`

### 검증 방법
- `없음`

### 비고
- `없음`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
