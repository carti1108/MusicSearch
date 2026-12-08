# [ARC-021] 아카이브 홈 보기 방식

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 아카이브 홈 목록 | `Shared/Core/Domain/Archive`, `Shared/Features/Archive`, `MusicSearch/Screens`, `MusicSearch/Platform` | 2026-12-08 |

---

## 1. 정책 개요
아카이브 홈의 기록을 캐러셀·리스트·앨범 벽 중 하나로 봅니다. 고른 보기는 기기에 남아 다음에 열 때도 그대로입니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **선택지** | `캐러셀`, `리스트`, `앨범 벽` 세 가지 |
| **기본값** | 캐러셀. 저장된 값이 없거나 모르는 값이면 캐러셀 |
| **저장** | 기기에만 저장한다. 앱을 다시 켜도 유지한다 |
| **바꾸기** | 헤더의 보기 버튼 메뉴에서 고르면 바로 바뀐다 |
| **필터** | 칩 필터([ARC-009](./ARC-009-multi-genre-filter-and-condition.md))는 세 보기에 똑같이 적용한다 |
| **탭** | 수정 화면을 연다([ARC-004](./ARC-004-track-edit-mode-handling.md)) |
| **삭제** | 리스트는 스와이프, 캐러셀·앨범 벽은 길게 눌러 `삭제`. 둘 다 확인 없이 바로 지운다([ARC-005](./ARC-005-swipe-immediate-deletion.md)) |

| 보기 | 모양 |
| :--- | :--- |
| 캐러셀 | 가운데 맞춤 커버 캐러셀. 가운데 앨범의 평점·세부장르를 보이고, 배경에 그 커버를 흐리게 깐다 |
| 리스트 | 한 줄에 기록 하나 |
| 앨범 벽 | 3열 커버 격자, 커버 아래 제목·아티스트 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 기록이 없으면 문구 없이 비워 둔다.
- 보기를 바꿔도 필터와 목록 순서([ARC-008](./ARC-008-main-list-sorting-and-dashboard.md))는 그대로다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 저장된 기록 데이터에는 영향이 없다.
- **연관 정책 / 안건**:
- [ARC-004: 트랙 수정 모드](./ARC-004-track-edit-mode-handling.md)
- [ARC-005: 즉시 삭제](./ARC-005-swipe-immediate-deletion.md)
- [ARC-008: 목록 정렬과 대시보드](./ARC-008-main-list-sorting-and-dashboard.md)
- [ARC-009: 장르 필터](./ARC-009-multi-genre-filter-and-condition.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared Domain: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveDisplayMode.swift` (선택지·기본값), `Interfaces/Services/ArchiveDisplayPreference.swift` (플랫폼이 구현하는 저장), `UseCases/FetchArchiveDisplayModeUseCase*.swift`, `SaveArchiveDisplayModeUseCase*.swift`
- Shared 화면: `Shared/Features/Archive/Sources/ArchiveInteractor.swift` (처음 뜰 때 저장값 읽기, `displayModeChanged` 때 저장), `Interface/Sources/ArchiveViewState.swift` (`displayMode`)
- iOS 저장: `MusicSearch/Platform/Sources/Archive/ArchiveDisplayPreferenceImpl.swift` (UserDefaults, 모르는 값은 캐러셀)
- iOS 화면: `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift` (보기 메뉴·전환), `ArchiveCarouselScreen.swift`, `ArchiveCarousel.swift`, `ArchiveGridView.swift`, `ArchiveItemViews.swift` (길게 눌러 삭제)

### 주요 값 및 원문 표현식
- `캐러셀`, `리스트`, `앨범 벽`, `삭제`
- 저장 값: `carousel`, `list`, `grid`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests`: 저장값 없음 → 캐러셀, 저장한 값을 읽음
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 저장된 보기로 시작, 보기를 바꾸면 화면 상태와 저장값이 바뀜
- `MusicSearch/Platform/Tests`: 모르는 저장값은 캐러셀, 저장 후 다시 읽으면 같은 값

### 변경 이력
- `2026-12-08 신규 제정: 아카이브 홈 보기 방식 세 가지와 기기 저장`
</details>
