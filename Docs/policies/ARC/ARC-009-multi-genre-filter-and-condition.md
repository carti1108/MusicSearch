# [ARC-009] 보관함 메인 다중 조건 필터링 및 장르 교집합(AND)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 메인 필터 (`ArchiveView`, `ArchiveFilterSheetView`) | `Features/Archive/ArchiveMain` | 2026-12-15 |

---

## 1. 정책 개요
보관함 메인 화면에서 원하는 곡을 빠르게 추려내기 위한 **필터 바텀시트 규격 및 장르 다중 선택 시의 조건식**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 필터 항목 | 동작 규격 및 조건식 | 기본 상태 |
| :--- | :--- | :--- |
| **필터 시트 높이** | 중간 높이로 열고 끝까지 끌어올릴 수 있다 | - |
| **필터 시트 구성** | 위에서부터 **종류**(`전체 / 앨범 / 곡` 하나 선택), **발매 형태**(종류가 앨범일 때만), **세부장르** 칩, **태그**, **체크**, 맨 아래 `초기화` | - |
| **종류** | `전체 / 앨범 / 곡` 중 하나([ARC-019](./ARC-019-album-track-archive-and-anchor.md)) | 전체 |
| **발매 형태** | 종류가 `앨범`일 때만 보인다. `싱글 / EP / 정규`를 여러 개 고를 수 있고, **고른 형태 중 하나라도 맞는(OR)** 앨범만 남는다. 형태가 비어 있는 앨범은 형태를 하나라도 고르면 빠진다([ARC-019](./ARC-019-album-track-archive-and-anchor.md)). 종류를 `전체`나 `곡`으로 바꾸면 고른 형태를 비운다 | 아무것도 고르지 않음 |
| **장르 다중 필터** | **교집합 (AND 조건)**: `selectedGenres.allSatisfy { track.genres.contains($0) }`. 칩에는 세부장르만 두고 자유 태그는 섞지 않는다([ARC-017](./ARC-017-custom-tagging-system.md)) | 전체 선택 해제 (모든 곡 노출) |
| **체크 조건** | 내 체크리스트 칩([ARC-022](./ARC-022-my-checklist.md)). 여러 개 고르면 **모두 켜진 기록만(AND)** 남는다. 항목이 0개면 숨긴다 | 아무것도 고르지 않음 |
| **초기화** | 종류·발매 형태·장르·태그·체크를 모두 기본 상태로 되돌린다 | - |
| **홈 화면** | 칩 줄을 두지 않는다. 필터가 하나라도 걸려 있으면 헤더의 필터 버튼을 채운 아이콘으로 표시한다 | 빈 아이콘 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 메인 화면 우측 상단 필터 아이콘을 탭하면 필터 바텀시트가 열립니다. 바꾼 조건은 바로 목록에 반영됩니다.
- 취향 지도의 "아카이브에서 보기"([MAP-001](../MAP/MAP-001-2d-spatial-genre-map.md))로 장르 필터가 걸린 경우에도 필터 버튼이 채워집니다.
- 필터 칩을 복수 선택하면 선택된 모든 장르를 동시에 만족하는 트랙만 메인 목록에 남습니다.
- 선택된 필터가 0개이면 필터링 없이 전체 트랙이 노출됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 필터 선택이 비어있으면 전체 트랙 노출
- **연관 정책 / 안건**:
- [OQ-ARC-004: 다중 장르 필터 AND 조건 검토](../open-questions.md#oq-arc-004-다중-장르-필터의-교집합and-조건-arc-009)
- [ARC-015: 13종 기본 추천 장르](./ARC-015-predefined-genres-metadata-scope.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveView.swift:20-29; MusicSearch/Features/Archive/ArchiveMain/Sources/TCA/Views/ArchiveFilterSheetView.swift:21-33`
- 신규 스택: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveListFilter.swift` (종류·장르 AND·체크 AND, `togglingCheck`·`keepingChecks(in:)`), `Shared/Features/Archive/Sources/ArchiveInteractor.swift` (필터 적용은 Interactor가 한다) (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift` (필터 버튼 채움 표시, 필터 시트의 종류·세부장르·초기화. 체크 칩은 ARC-022), `MusicSearch/Screens/Sources/Common/ScreenDisplay.swift` (`ArchiveListFilter.with(kind:)`). 장르 칩은 아직 세부장르 ID를 보여 주고 표시 이름은 후속 작업
- 발매 형태 필터(#80): `Shared/Core/Domain/Archive/Sources/Entities/ArchiveListFilter.swift`(`releaseTypes`, `selectingKind`, `togglingReleaseType`), `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift`(`ArchiveFilterSheet.releaseTypeSection`)

### 주요 값 및 원문 표현식
- `장르 필터: selectedGenreFilters.allSatisfy { track.genres.contains($0) }, 필터 시트 중간·전체 높이, 초기화`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests/ArchiveListFilterTests`(장르 교집합, 다시 누르면 해제, 종류와 평가 동시 적용), `Shared/Features/Archive/Tests/ArchiveInteractorTests`(필터 변경과 재로딩 후 유지)
- `MusicSearch/Screens/Tests/Screens/ScreenDisplayTests`: 종류를 바꿔도 나머지 조건 유지, 곡 전개 조건 하나만 바뀜
- 발매 형태 필터(#80): `ArchiveListFilterTests`(OR, 비어 있는 앨범 제외, 곡으로 바꾸면 비움, 장르·태그를 골라도 유지), `ScreenDisplayTests`(전체로 바꾸면 비움, 곡 전개를 바꿔도 유지, 이름)

### 비고
- `open-question OQ-ARC-004 관련 (교집합 AND 대신 합집합 OR 변경 검토 중)`

### 변경 이력
- `2026-12-15 발매 형태 필터 추가: 종류가 앨범일 때만, 여러 개 고르면 OR, 종류를 바꾸면 비움 (#80)`
- `2026-12-15 곡 전개 평가 조건을 내 체크리스트 조건(ARC-022, AND)으로 대체, 시트 구성에 태그·체크 명시`
- `2026-12-10 필터 시트에서 곡 전개 평가 조건을 뺌(화면 노출 보류, 도메인 조건 규칙은 유지)`
- `2026-12-08 필터 시트의 곡 전개 평가를 토글에서 칩 3개(누르면 켜고 끔)로 변경 (조건 규칙 변경 없음, #44)`
- `2026-12-08 홈 칩 줄 폐지: 종류·세부장르를 필터 시트로 옮기고 초기화 추가, 시트 높이 300pt 고정 → 중간·전체, 필터가 걸리면 필터 버튼 채움`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-12-07 곡 전개 평가 토글을 3개로 명시, 홈 칩 줄은 세부장르만 둔다는 규칙 추가 (#42)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
