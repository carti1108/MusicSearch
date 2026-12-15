# [ARC-002] 신규 트랙 기본 메타데이터 및 기본값 설정

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 추가 리듀서 (`AddArchiveFeature`) | `Features/Archive/AddArchive` | 2026-12-15 |

---

## 1. 정책 개요
사용자가 트랙을 직접 수기 추가할 때, 사용자의 입력 부담을 줄이고 데이터 기본값을 보장하기 위해 **주요 메타데이터 필드에 합리적인 초기 기본값을 자동 부여**합니다.

---

## 2. 상세 규칙 및 기준
| 메타데이터 필드 | 기본 설정값 | 허용 범위 및 단위 | 설명 |
| :--- | :---: | :--- | :--- |
| **평점** (`rating`) | **3.0점** | 0.0 ~ 5.0 (0.5 단위 스텝) | 신규 등록 시 중간 기본값으로 자동 세팅 |
| **발매 형태** (`albumType`) | **없음 (비어 있음)** | 싱글 / EP / 정규 / 비어 있음 | 앨범 기록에만 쓴다. 검색에서 고르면 자동 추정한다([ARC-019](./ARC-019-album-track-archive-and-anchor.md)) |
| **청취일자** (`listenDate`) | **현재 일시** | `Date()` | 작성 시점의 로컬 시스템 일시 |
| **평가 3요소** | **모두 OFF (false)** | true / false | 곡 전개 평가: 인트로가 좋음 / 중반까지 좋음 / 끝까지 좋음 개별 플래그. **화면 입력 보류**(2026-12-10): 기록 시트에 보이지 않고 저장값은 기본값 그대로. 자유 태그([ARC-017](./ARC-017-custom-tagging-system.md))로 옮길지 태그 고도화 때 정한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 트랙 추가 화면 진입 시 별도의 사용자 조작 없이도 상기 기본값들이 입력 폼에 미리 채워진 상태로 노출됩니다.
- 사용자는 필요 시 해당 항목들을 터치하여 자유롭게 변경할 수 있습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 수정 모드(`ARC-004`) 진입 시에는 기본값이 아닌 기존 저장된 트랙의 값이 유지됩니다.
- **연관 정책 / 안건**:
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ARC-004: 트랙 수정 모드 처리](./ARC-004-track-edit-mode-handling.md)
- [ARC-015: 13종 기본 추천 장르](./ARC-015-predefined-genres-metadata-scope.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:34-43; MusicSearch/Features/Archive/AddArchive/Sources/TCA/Views/AddArchiveView.swift:101-106`
- Shared: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItemDraft.swift` (`new(listenDate:)`, `setRating(_:)` 0~5·0.5 단위), 현재 시각은 `ArchiveCalendar.now()` (#41)
- iOS 기록 시트(#44): `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (평점은 `MSDesignSystem`의 `DSStarRating` 별 5개·반 별, 곡 전개 평가 입력은 보류로 없음)
- 발매 형태 기본값 없음(#80): `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItemDraft.swift`(`new`에서 `releaseType = nil`)

### 주요 값 및 원문 표현식
- `기본 평점 3.0점 (범위 0.0~5.0, 0.5단위), 발매 형태 기본값 없음, 기본 청취일 현재일시(Date()), 평가 3요소 모두 false`

### 검증 방법
- `Shared ArchiveItemDraftTests`: 새 기록 기본값, 평점 0.5 단위 반올림과 범위 제한
- `Shared ArchiveEditorInteractorTests`: 새 기록 첫 화면 값

### 비고
- `평가 3요소는 코드의 TrackProgression(isIntroGood, isGoodUntilMiddle, isGoodUntilEnd)이다`

### 변경 이력
- `2026-12-15 앨범 유형 기본값 '정규'와 '기타' 값 삭제: 발매 형태는 기본값 없이 ARC-019 자동 추정·직접 고르기를 따름 (#80)`
- `2026-12-10 곡 전개 평가 화면 입력 보류: 기록 시트에서 뺌. 데이터(TrackProgression)는 유지하고 새 기록은 모두 false로 저장, 태그 기능(ARC-017) 고도화 때 다시 정함`
- `2026-12-08 기록 시트의 곡 전개 평가 입력을 토글 3줄에서 한 줄 칩 3개로 변경 (값 규칙 변경 없음, #44)`
- `2026-12-07 평가 3요소 이름을 곡 전개 평가(인트로가 좋음 / 중반까지 좋음 / 끝까지 좋음)로 정정, 피벗 후에도 유지 (#42)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared ArchiveItemDraft (#41)`
</details>
