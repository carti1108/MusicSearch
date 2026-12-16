# [ARC-008] 보관함 메인 목록 정렬

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 메인 (`ArchiveRepositoryImpl`, `ArchiveFeature`, `ArchiveDashboardCardsView`) | `Features/Archive/ArchiveMain` | 2026-12-15 |

---

## 1. 정책 개요
보관함 메인 화면의 트랙 정렬 기준을 정의합니다. 상단 대시보드 요약 카드는 2026-12-15에 없애고, 총 기록 수와 최빈 장르는 통계 탭 요약 줄([ARC-024](./ARC-024-top-artist-stats.md))로 옮겼습니다.

---

## 2. 상세 규칙 및 기준
| 영역 | 표시 항목 | 계산 및 정렬 규칙 | 사용자 노출 문구 포맷 |
| :--- | :--- | :--- | :--- |
| **메인 트랙 목록** | 정렬 순서 | **청취일자(`listenDate`) 최신순 내림차순 고정** | - |
| ~~**대시보드 카드 1·2**~~ | ~~총 기록 곡 수 · 최빈 장르~~ | 2026-12-15 폐지. 통계 탭 요약 줄로 옮김([ARC-024](./ARC-024-top-artist-stats.md)) | - |
| **빈 보관함** | 기록이 0건일 때(필터와 무관) | 목록 대신 빈 화면을 보인다. 버튼은 ＋(기록 추가)와 같은 동작 | 제목 `아직 남긴 기록이 없어요`, 설명 `들은 곡이나 앨범을 검색해서 첫 기록을 남겨 보세요.`, 버튼 `기록 추가` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 트랙을 새로 추가하거나 삭제하면 메인 목록에 바로 반영됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [ARC-005: 트랙 삭제 및 UI 업데이트](./ARC-005-swipe-immediate-deletion.md)
- [ARC-009: 다중 조건 필터링](./ARC-009-multi-genre-filter-and-condition.md)
- [ARC-024: 많이 들은 아티스트 통계](./ARC-024-top-artist-stats.md) — 총 기록 수·최빈 장르를 옮겨 받음

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:15-19; MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveDashboardCardsView.swift:23-28`
- 신규 스택: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveOverview.swift` (청취일 최신순, 총 건수, 최빈 장르), `Shared/Features/Archive/Sources/ArchiveInteractor.swift` (기록 0건이면 `없음`) (#41)

### 주요 값 및 원문 표현식
- `정렬 기준: listenDate reverse 고정`
- `아직 남긴 기록이 없어요`, `들은 곡이나 앨범을 검색해서 첫 기록을 남겨 보세요.`, `기록 추가`

### 검증 방법
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 최신순 목록과 대시보드, 0건이면 `없음`, 삭제 후 최빈 장르 재계산. `Shared/Core/Domain/Archive/Tests/FetchArchiveOverviewUseCaseTests`

### 비고
- `최빈 장르 건수가 같으면 장르 ID 이름순으로 앞선 장르를 쓴다(정책에 규칙이 없어 Shared 구현에서 정한 해석, #41)`
- `삭제 직후에도 최빈 장르를 다시 센다. 기존 iOS 코드는 삭제 시 총 건수만 갱신했다`

### 변경 이력
- `2026-12-16 빈 보관함 화면 문구·버튼 추가 (#105)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
- `2026-12-15 대시보드 카드 2장 폐지, 총 기록 수·최빈 장르는 통계 탭 요약 줄로 옮김 (ARC-024, #82)`
</details>
