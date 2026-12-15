# [ARC-006] 가상 스마트 폴더 4개 분류 체계

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 폴더 화면 (`ArchiveFolderFeature`, `ArchiveFolderView`) | `Features/Archive/ArchiveFolder` | 2026-12-15 |

---

## 1. 정책 개요
보관함은 사용자가 수동으로 폴더를 만들고 곡을 일일이 집어넣는 방식 대신, **저장된 트랙의 메타데이터를 기반으로 실시간 자동 분류되는 4대 스마트 폴더 체계**를 제공합니다.

---

## 2. 상세 규칙 및 기준
| 스마트 폴더 탭 | 분류 기준 필드 | 하위 폴더 표시 명칭 포맷 | 예시 |
| :--- | :--- | :--- | :--- |
| **발매연도** | `releaseDate` | `{year}년 발매` | `2024년 발매` |
| **청취연도** | `listenDate` | `{year}년 청취` | `2026년 청취` |
| **장르별** | 세부장르 ID (`genreIDs`) | 세부장르 표시 이름 | `Dream Pop`, `Shoegaze` |
| **별점별** | `rating` | `★` 개수 표기 (5.0 ~ 0.5) | `★★★★★` (5점) |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 상단 세그먼트 컨트롤을 통해 4개 탭 간을 전환합니다.
- 각 폴더 셀의 우측 서브타이틀에는 해당 분류에 포함된 트랙 수가 **`{count} 곡`** 형식으로 실시간 노출됩니다.
- 트랙이 0개인 가상 폴더는 자동으로 목록에서 제외됩니다.
- 폴더 상세에는 **`아티스트` 폴더**도 있습니다. 통계 탭에서 아티스트를 누를 때만 시트로 열리고, 세그먼트 탭에는 넣지 않습니다(5번째 세그먼트 없음). 같은 아티스트 판단은 [ARC-024](./ARC-024-top-artist-stats.md)를 따르고, 기록은 최신순입니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 수동 커스텀 폴더 생성 기능은 미지원
- **연관 정책 / 안건**:
- [OQ-ARC-003: 커스텀 폴더 잔재 코드 검토](../open-questions.md#oq-arc-003-커스텀-폴더-기능-미구현잔재-코드-arc-006)
- [ARC-007: 연도별 폴더 계층형 드릴다운](./ARC-007-year-folder-hierarchical-drilldown.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveFolder/Sources/TCA/ArchiveFolderFeature.swift:60-106; MusicSearch/Features/Archive/ArchiveFolder/Sources/TCA/Views/ArchiveFolderView.swift:21-45`
- 신규 스택: `Shared/Features/ArchiveFolder/Sources/ArchiveFolderInteractor.swift`, `Shared/Core/Domain/Archive/Sources/UseCases/FetchSmartFoldersUseCaseImpl.swift` (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveFolder/ArchiveFolderScreenView.swift`, `MusicSearch/Screens/Sources/Common/ScreenDisplay.swift` (`FolderTab`: 발매연도·청취연도·장르별·별점별, 기본 장르별). 장르 폴더 이름은 아직 세부장르 ID를 그대로 보여 주고 표시 이름은 후속 작업

### 주요 값 및 원문 표현식
- `4개 탭: 발매연도('{year}년 발매'), 청취연도('{year}년 청취'), 장르별(세부장르 표시 이름), 별점별('★★★★★')`

### 검증 방법
- `Shared/Features/ArchiveFolder/Tests/ArchiveFolderInteractorTests`: 탭별 스마트 폴더, 폴더 선택·닫기. `Shared/Core/Domain/Archive/Tests/FetchSmartFoldersUseCaseTests`
- `MusicSearch/Screens/Tests/Screens/ScreenDisplayTests`: 탭별 폴더 고르기

### 비고
- `open-question OQ-ARC-003 관련 (미사용 커스텀 폴더 코드 정리 또는 기능 추가 여부 검토)`

### 변경 이력
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-12-07 장르별 폴더 기준을 세부장르로, 폴더 이름을 세부장르 표시 이름으로 변경. Shared는 아직 ID를 제목으로 씀 (#42)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
- `2026-12-15 폴더 상세에 아티스트 폴더 추가(통계 탭에서만 시트로 엶, 세그먼트는 4개 그대로) (ARC-024, #82)`
</details>
