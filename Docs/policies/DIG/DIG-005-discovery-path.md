# [DIG-005] 발견 경로

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 크레이트에 담은 곡, 크레이트에서 정식으로 남긴 기록 | `Shared/Core/Domain/Archive`, `Shared/Core/Data/Archive`, `MusicSearch/Platform/Sources/Archive`, `Shared/Features/{Digging,Crate,ArchiveEditor}` | 2026-12-25 |

---

## 1. 정책 개요
디깅으로 찾은 곡에는 어디서 출발해 무엇을 따라가 찾았는지를 남깁니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[DIG-005-A]** | **저장하는 값** | **바로 전 출발점**과 **따라간 단서 하나**만 저장한다. 예: `A 곡 → 프로듀서 X`. 장르 지도에서 시작했으면 출발점은 `장르 지도`이고 아티스트는 비워 둔다([MAP-002-E](../MAP/MAP-002-subgenre-crate-listening-and-archiving.md)) |
| **[DIG-005-B]** | **저장하지 않는 값** | 그보다 앞선 경로. A에서 B를 찾고 B에서 C를 찾았으면 C에는 `B 곡 → 단서`만 남는다 |
| **[DIG-005-C]** | **남기는 때** | 크레이트에 담을 때 남긴다. 정식으로 기록하면 그 기록에 옮겨 저장한다 |
| **[DIG-005-D]** | **없는 경우** | 디깅을 거치지 않은 기록(검색, 직접 입력, 이전에 남긴 기록)에는 발견 경로가 없다 |
| **[DIG-005-E]** | **보이는 곳** | **크레이트 항목**과 **기록 상세**(저장한 기록을 누르면 열리는 기록 시트, [ARC-004](../ARC/ARC-004-track-edit-mode-handling.md))에 **읽기 전용**으로 보인다. 사용자가 고치거나 지울 수 없다 |
| **[DIG-005-F]** | **출발점이 바뀔 때** | 크레이트에 담은 시점의 글자를 그대로 둔다. 출발점 기록을 지우거나 이름을 고쳐도 발견 경로는 바뀌지 않는다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 발견 경로는 앱이 남깁니다. 사용자가 입력하지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [DIG-003: 단서 디깅](./DIG-003-clue-digging-flow.md), [DIG-004: 크레이트](./DIG-004-crate.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 도메인(#118): `Shared/Core/Domain/Archive/Sources/Entities/DiscoveryPath.swift` (출발점 제목·아티스트와 단서를 글자로만 둠), `ArchiveItem.swift`·`CrateItem.swift` (`discoveryPath`), `ArchiveItemDraft.swift` (`fill(from: CrateItem)`으로 옮기고, 밖에서는 읽기만 함)
- iOS 저장(#118): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV4.swift` (`discoveryOriginTitle`·`discoveryOriginArtist`·`discoveryClue`). 도메인 변환은 `Shared/Core/Data/Archive/Sources/DTO/ArchiveItemRecordDTO+Domain.swift`
- 남기기(#124): `Shared/Features/Digging/Interface/Sources/DiggingOrigin.swift`의 `discoveryPath(following:)`. 단서 글자는 `DiggingClue.title`
- 표시(#124): `MusicSearch/Screens/Sources/Common/DiscoveryPathDisplay.swift`, 크레이트 `CrateScreenView.swift`, 기록 시트 `ArchiveEditorScreenView.swift` (E)

### 주요 값 및 원문 표현식
- `발견 경로 = 바로 전 출발점(제목, 아티스트) + 단서 하나`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests`: `CrateUseCaseTests`(기록으로 바꿀 때 발견 경로를 옮김), `ArchiveItemDraftTests`(수정해도 그대로)
- `MusicSearch/Platform/Tests/Archive`: `ArchiveMigrationTests`(이전 기록은 비어 있음), `ArchiveLocalDataSourceImplTests`(왕복)
- `Shared/Core/Data/Archive/Tests/ArchiveRepositoryImplTests`: 도메인 변환, 값이 일부만 있으면 발견 경로 없음
- `DiggingInteractorTests`(담을 때 남김, 크레이트의 곡이 출발점이 됨), `ArchiveEditorInteractorTests`(기록으로 옮김), `TrackPreviewDisplayTests`(표시 글자)

### 비고
- `표시 형식 = 출발점 제목 · 출발점 아티스트 → 단서`. 예: `Alison · Slowdive → 이 아티스트의 다른 앨범`. 아티스트가 비어 있으면 가운뎃점 없이 `장르 지도 → Shoegaze`

### 변경 이력
- `2026-12-26 도메인 변환이 iOS에서 Shared Data로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 장르 지도에서 시작한 경로의 값과 표시 형식 추가(A) (MAP-002, #110)`
- `2026-12-25 디깅에서 남기고 크레이트·기록 시트에 표시하는 화면 구현, 근거 코드 갱신. 규칙은 그대로 (#124)`
- `2026-12-25 크레이트 항목·기록 상세에 읽기 전용 표시, 출발점을 지우거나 고쳐도 담은 시점의 글자 유지. OQ-DIG-004 해소 (#118)`
- `2026-12-25 제정: 바로 전 출발점과 단서 하나만 저장 (#109, #117)`
</details>
