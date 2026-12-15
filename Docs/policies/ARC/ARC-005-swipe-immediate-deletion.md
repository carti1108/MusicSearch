# [ARC-005] 트랙 스와이프 즉시 삭제 및 낙관적 UI 업데이트

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 메인 뷰 (`ArchiveView`, `ArchiveFeature`) | `Features/Archive/ArchiveMain` | 2026-12-08 |

---

## 1. 정책 개요
보관함 메인 트랙 목록에서 사용자가 트랙을 삭제할 때, **별도의 확인 팝업 없이 즉각적인 스와이프 제스처로 삭제**를 수행하고 낙관적 UI(Optimistic UI)로 즉시 화면에 반영합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규격 및 설정 | 비고 |
| :--- | :--- | :--- |
| **제스처 방식** | **좌측 부분 스와이프 (Trailing Swipe)** | '삭제' 버튼 노출 후 탭 |
| **풀 스와이프 (`allowsFullSwipe`)** | **`false` (비활성화)** | 오작동 방지를 위해 끝까지 당겨 삭제하는 동작 차단 |
| **확인 알럿 (Confirm Popup)** | **없음 (즉시 삭제)** | 탭 즉시 로컬 DB 삭제 태스크 실행 |
| **화면 반영 방식** | **낙관적 UI 업데이트** | 비동기 DB 작업 완료 전 UI 목록에서 즉각 제거 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 행을 왼쪽으로 스와이프하면 빨간색 **[삭제]** 버튼이 노출됩니다.
- [삭제] 버튼 탭 시 해당 셀이 즉시 사라집니다.
- 만약 DB 삭제 실패 시 화면 재진입(`.onAppear`) 시점에 원본 데이터를 다시 동기화하여 복구합니다.
- 캐러셀·앨범 벽 보기([ARC-021](./ARC-021-archive-home-display-mode.md))에는 스와이프가 없어, 길게 눌러 나오는 메뉴의 **[삭제]**로 지웁니다. 확인 없이 바로 지우는 것은 같습니다.
- 길게 누르기 메뉴는 **[{앱 이름}에서 듣기]**([ARC-023](./ARC-023-listen-in-music-app.md))를 위에, **[삭제]**를 맨 끝에 빨간색으로 둡니다.
- 기록 시트의 **[기록 삭제]**만 확인 창을 띄웁니다([ARC-004](./ARC-004-track-edit-mode-handling.md)).

---

## 4. 예외 및 연관 정책
- **예외 사항**: DB 삭제 실패 시 `.onAppear` 시점에 원본 복원
- **연관 정책 / 안건**:
- [OQ-ARC-002: 삭제 확인 팝업/Undo 부재 검토](../open-questions.md#oq-arc-002-트랙-삭제-시-확인-팝업-부재-arc-005)
- [ARC-008: 보관함 메인 목록 정렬](./ARC-008-main-list-sorting-and-dashboard.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveView.swift:112-118; MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/ArchiveFeature.swift:122-133`
- 신규 스택: `Shared/Features/Archive/Sources/ArchiveInteractor.swift` (낙관적 삭제, 실패 시 다시 불러와 복구), `Shared/Core/Domain/Archive/Sources/UseCases/DeleteArchiveItemUseCaseImpl.swift` (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift` (목록을 밀어 바로 삭제, 확인 알럿 없음)

### 주요 값 및 원문 표현식
- `삭제 확인 팝업 없음 (즉시 삭제), 풀 스와이프 불가 (allowsFullSwipe: false)`

### 검증 방법
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 저장 전에 목록·대시보드에서 빠짐, 삭제 실패 시 다시 불러와 항목 복구

### 비고
- `open-question OQ-ARC-002 관련 (사용자 실수 방지를 위한 확인 얼럿 또는 Undo 토스트 도입 검토)`

### 변경 이력
- `2026-12-15 길게 누르기 메뉴에 듣기(위)·삭제(맨 끝, 빨간색) 순서, 시트 삭제만 확인 창 (#77)`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-12-08 캐러셀·앨범 벽 보기의 길게 눌러 삭제 추가 (ARC-021)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
