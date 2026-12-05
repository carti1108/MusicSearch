# [ARC-008] 보관함 메인 목록 정렬 및 실시간 대시보드 통계

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 메인 (`ArchiveRepositoryImpl`, `ArchiveFeature`, `ArchiveDashboardCardsView`) | `Features/Archive/ArchiveMain` | 2026-12-05 |

---

## 1. 정책 개요
보관함 메인 화면의 트랙 정렬 기준과 상단 대시보드 요약 카드의 실시간 통계 표기 규정을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 영역 | 표시 항목 | 계산 및 정렬 규칙 | 사용자 노출 문구 포맷 |
| :--- | :--- | :--- | :--- |
| **메인 트랙 목록** | 정렬 순서 | **청취일자(`listenDate`) 최신순 내림차순 고정** | - |
| **대시보드 카드 1** | 총 기록 곡 수 | 보관함 전체 트랙 개수 집계 | `총 {count} 곡을 기록했어요.` |
| **대시보드 카드 2** | 최빈 장르 | 전체 곡 중 가장 많이 등록된 상위 1개 장르 | `가장 즐겨듣는 장르: {topGenreName}` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 트랙을 새로 추가하거나 삭제하면 상단 대시보드 통계 카드 수치와 최빈 장르가 즉각 실시간 갱신됩니다.
- 저장된 트랙이 0곡인 경우 최빈 장르는 `'없음'`으로 표기됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 저장된 트랙이 없을 경우 최빈 장르: '없음'
- **연관 정책 / 안건**:
- [ARC-005: 트랙 삭제 및 UI 업데이트](./ARC-005-swipe-immediate-deletion.md)
- [ARC-009: 다중 조건 필터링](./ARC-009-multi-genre-filter-and-condition.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:15-19; MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveDashboardCardsView.swift:23-28`
- 신규 스택: `Shared/Features/Archive/Shared/Domain/Sources/Entities/ArchiveOverview.swift` (청취일 최신순, 총 건수, 최빈 장르), `Shared/Features/Archive/ArchiveMain/Sources/ArchiveInteractor.swift` (기록 0건이면 `없음`) (#41)

### 주요 값 및 원문 표현식
- `정렬 기준: listenDate reverse 고정`

### 검증 방법
- `Shared/Features/Archive/ArchiveMain/Tests/ArchiveInteractorTests`: 최신순 목록과 대시보드, 0건이면 `없음`, 삭제 후 최빈 장르 재계산. `Shared/Features/Archive/Shared/Domain/Tests/FetchArchiveOverviewUseCaseTests`

### 비고
- `최빈 장르 건수가 같으면 장르 ID 이름순으로 앞선 장르를 쓴다(정책에 규칙이 없어 Shared 구현에서 정한 해석, #41)`
- `삭제 직후에도 최빈 장르를 다시 센다. 기존 iOS 코드는 삭제 시 총 건수만 갱신했다`

### 변경 이력
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
