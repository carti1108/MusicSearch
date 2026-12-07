# [ARC-004] 트랙 수정(Edit Mode) 처리 정책

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 수정 화면 (`AddArchiveFeature`, `AddArchiveView`) | `Features/Archive/AddArchive` | 2026-12-07 |

---

## 1. 정책 개요
보관함에 저장된 기존 트랙을 탭하여 진입하는 **수정 모드(`isEditMode == true`)**에서의 식별자 불변성 유지 및 UI 인터랙션 규칙을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 신규 등록 모드 (`isEditMode == false`) | 수정 모드 (`isEditMode == true`) |
| :--- | :--- | :--- |
| **트랙 고유 식별자 (`id`)** | 신규 `UUID()` 발급 | **기존 `editTrackId` 불변 유지** |
| **플랫폼 식별자 (`platformIDs`)** | 신규 매핑값 저장 | **기존 연결된 ID 유지** (외부 연동 보존) |
| **외부 음원 검색 버튼** | 기록 시트에 없음. 검색은 홈 ＋ → 곡·앨범 검색에서 하고, 고른 작품으로 채운 시트를 연다 | 기록 시트에 없음 (신규와 같음) |
| **저장 동작** | SwiftData `insert` | SwiftData 대상 레코드 **필드별 덮어쓰기 (`update`)** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 수정 모드로 진입하면 화면 상단 타이틀이 '트랙 수정'으로 표시됩니다.
- 기존에 작성된 제목, 아티스트, 평점, 메모, 장르, 커버 이미지가 그대로 복원되어 노출됩니다.
- 저장을 완료하면 이전 화면으로 복귀하며 메인 목록이 즉시 갱신됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [ARC-001: 필수 입력값 유효성 검증](./ARC-001-new-track-input-validation.md)
- [ARC-002: 신규 트랙 기본값](./ARC-002-default-metadata-values.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:55-80, 252-260; MusicSearch/Features/Archive/Shared/Data/Sources/ArchiveRepositoryImpl.swift:131-156`
- Shared: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItemDraft.swift` (`init(editing:calendar:)`: ID·플랫폼 ID·태그 유지), `Shared/Core/Domain/Archive/Sources/UseCases/SaveArchiveItemUseCaseImpl.swift` (수정은 update), `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (제목 '기록 수정') (#41)
- 검색 위치(#43): `Shared/App/Sources/Root/RootRouter.swift` (`routeToSearch`: ＋로 검색을 아카이브 탭 위에 쌓음), `Shared/App/Sources/Root/RootInteractor.swift` (검색에서 고르면 `.searchedTrack`·`.searchedAlbum`으로 기록 시트를 엶)
- Shared 조립: `Shared/App/Sources/Root/RootInteractor.swift`·`RootRouter.swift` (메인·폴더 상세에서 항목을 고르면 `ArchiveEditorStart.edit`로 기록 화면을 모달로 연다) (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (수정으로 열면 기존 값을 채운 같은 기록 화면, 저장 버튼으로 수정 저장)

### 주요 값 및 원문 표현식
- `editTrackId(UUID) 불변 유지, !isEditMode 조건부 버튼 노출`

### 검증 방법
- `Shared ArchiveItemDraftTests`·`SaveArchiveItemUseCaseTests`: 수정 시 ID 유지와 덮어쓰기, 없는 항목 오류
- `Shared ArchiveEditorInteractorTests`: 수정 모드 제목, 저장 실패 알럿
- `Shared RootRoutingTests`: ＋를 누르면 검색이 쌓이고, 곡을 고르면 그 곡으로 채운 기록 시트가 열리는지
- `Shared RootRoutingTests`: 메인·폴더 상세에서 항목을 고르면 그 항목 수정 화면, 저장하면 모달을 내리고 목록 갱신

### 비고
- `검색은 iTunes 검색이다 (ADR-0018). 기록 시트 안 검색 버튼은 HIG "시트는 한 번에 하나"에 따라 없앴다 (ARC-020과 같은 점검)`

### 변경 이력
- `2026-12-07 외부 음원 검색 버튼 규칙 변경: 기록 시트에서 없애고 검색은 홈 ＋에서 먼저 한다 (#43, HIG 점검)`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared 기록 화면 수정 모드 (#41)`
- `2026-12-06 Shared Root 조립 근거 코드·검증 방법 추가 (규칙 변경 없음, #41)`
</details>
