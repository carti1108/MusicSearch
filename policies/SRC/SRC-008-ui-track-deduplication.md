# [SRC-008] UI DiffableDataSource 중복 트랙 필터링

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 검색 결과 뷰 컨트롤러 (`TrackSearchViewController`) | `Features/TrackSearch/Feature` | 2026-10-15 |

---

## 1. 정책 개요
컬렉션뷰 `DiffableDataSource` 스냅샷 구성 시 동일 식별자 충돌로 인한 앱 크래시를 방지하기 위해 **`seen` Set을 통한 사전 중복 필터링**을 수행합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 처리 규칙 | 비고 |
| :--- | :--- | :--- |
| **중복 필터링 로직** | `tracks.filter { seen.insert($0).inserted }` | 순서를 보존하며 최초 1개 요소만 유지 |
| **대상 컬렉션뷰** | `UICollectionViewDiffableDataSource` | 중복 Key 충돌 방지 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 검색 결과 목록에 중복 트랙이 포함되어 있더라도 UI 크래시 없이 고유한 트랙들만 매끄럽게 렌더링됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-SRC-003: UUID 발급으로 인한 중복 트랙 노출 버그](../open-questions.md#oq-src-003-diffabledatasource-중복-트랙-표시-버그-src-008)
- [SRC-004: 무한 스크롤 트리거](./SRC-004-infinite-scroll-trigger.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/TrackSearch/Feature/Sources/Views/TrackSearchViewController.swift:128-130; MusicSearch/Core/Domain/Entities/Track.swift:10, 23`

### 주요 값 및 원문 표현식
- `let uniqueTracks = tracks.filter { seen.insert($0).inserted }`

### 검증 방법
- `없음`

### 비고
- `open-question OQ-SRC-003 관련 (Last.fm 트랙에 UUID 발급 시 중복 필터가 우회되는 버그 수정 예정)`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
</details>
