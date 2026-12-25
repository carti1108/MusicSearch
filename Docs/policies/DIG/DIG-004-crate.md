# [DIG-004] 크레이트 (디깅 후보 칸)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 디깅 화면, 크레이트 화면, 아카이브 홈 상단 버튼 | `Shared/Core/Domain/Archive`, `Shared/Core/Data/Archive`, `MusicSearch/Platform/Sources/Archive`, `Shared/Features/{Crate,Digging,Archive}`, `MusicSearch/Screens` | 2026-12-25 |

---

## 1. 정책 개요
크레이트는 디깅하다 마음에 든 곡을 정식으로 기록하기 전에 담아 두는 후보 칸입니다. 사용자가 직접 담은 곡만 들어 있습니다. 세부장르의 대표 곡을 앱이 골라 보여 주던 옛 크레이트(2026-12-12 폐기, [MAP-002](../MAP/MAP-002-subgenre-crate-listening-and-archiving.md)의 옛 정책)와 이름은 같지만 다른 기능입니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[DIG-004-A]** | **개수** | 크레이트는 **하나만** 둔다. 여러 개로 나누지 않는다 |
| **[DIG-004-B]** | **담을 수 있는 곡 수** | **제한 없음** |
| **[DIG-004-C]** | **사라지는 때** | ① 정식으로 기록했을 때 ② 사용자가 직접 뺐을 때. 둘뿐이다. 시간이 지났다고 자동으로 지우지 않는다 |
| **[DIG-004-D]** | **다시 디깅** | 담은 곡을 출발점으로 다시 단서를 따라갈 수 있다([DIG-003](./DIG-003-clue-digging-flow.md)) |
| **[DIG-004-E]** | **다시 듣기** | 담은 곡을 30초 미리듣기로 다시 듣는다([COM-009](../COM/COM-009-global-audio-preview.md)) |
| **[DIG-004-F]** | **정식 기록** | 기존 기록 시트에서 저장한다. 크레이트에서 바로 저장하지 않는다. 필수 입력값([ARC-001](../ARC/ARC-001-new-track-input-validation.md)), 기본값([ARC-002](../ARC/ARC-002-default-metadata-values.md)), 같은 기록 검사([ARC-003-C](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md))는 다른 새 기록과 같다 |
| **[DIG-004-G]** | **아카이브와 구분** | 크레이트의 곡은 기록이 아니다. 아카이브 목록, 스마트 폴더, 통계, 취향 지도에 넣지 않는다 |
| **[DIG-004-H]** | **같은 곡 담기** | 이미 크레이트에 있는 곡은 다시 담지 않는다. **처음 담은 항목과 발견 경로를 그대로 둔다.** 같은 곡은 곡 기록과 같은 기준(제목 + 아티스트 + 앨범 이름, 대소문자·공백 무시, [ARC-003-A](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md))으로 가린다 |
| **[DIG-004-I]** | **이미 기록한 곡** | 아카이브에 있는 곡도 담을 수 있다. 크레이트에서 **"기록됨"**으로 표시한다 |
| **[DIG-004-J]** | **여는 곳** | **아카이브 탭 상단의 크레이트 버튼**과 디깅 화면 오른쪽 위 `크레이트` 버튼. 아카이브 버튼에는 담은 곡 수를 배지로 단다. 0곡이면 배지가 없고, 100곡부터는 `99+`로 줄여 쓴다. 0곡이어도 버튼은 누를 수 있고 빈 크레이트 문구를 보인다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 크레이트에서 곡을 골라 기록하면 그 곡으로 채운 기록 시트가 열립니다.
- 저장하면 그 곡이 크레이트에서 빠집니다. 저장하지 않고 시트를 닫으면 크레이트에 그대로 남습니다.
- "기록됨" 곡을 다시 기록하려고 저장하면 같은 기록 안내([ARC-003-C](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md))가 뜨고, 저장되지 않으므로 크레이트에 그대로 남습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [DIG-005: 발견 경로](./DIG-005-discovery-path.md) — 담을 때 남기고, 기록할 때 넘긴다

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 도메인(#118): `Shared/Core/Domain/Archive/Sources/Entities/CrateItem.swift` (`CrateItem`, `CrateTrack`, `CrateEntry.isRecorded`), `Interfaces/Repositories/CrateRepository.swift`, `UseCases/AddCrateItemUseCase.swift` (H), `RemoveCrateItemUseCase.swift` (C), `FetchCrateUseCase.swift` (I), `RecordCrateItemUseCase.swift` (C, F: 저장한 뒤 크레이트에서 뺌), 기록 값 채우기 `Entities/ArchiveItemDraft.swift` (`fill(from: CrateItem)`)
- iOS 저장(#118): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV4.swift` (`SDCrateTrack`, 기록과 다른 모델), `CrateLocalDataSourceImpl.swift`. 도메인 변환과 오류는 `Shared/Core/Data/Archive/Sources/CrateRepositoryImpl.swift`
- 담기(#124): `Shared/Features/Digging/Sources/DiggingInteractor.swift`의 `addToCrate`. 연달아 눌러도 한 번만 담는다
- 크레이트 화면(#124): `Shared/Features/Crate/Sources/CrateInteractor.swift` (C·D·E·F·I), `MusicSearch/Screens/Sources/Crate/CrateScreenView.swift`
- 정식 기록(#124): `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift`의 `store` (`ArchiveEditorStart.crateItem`)
- 앱 조립(#124): `Shared/App/Sources/AppEnvironment.swift`, `Root/RootComponent.swift`, `Root/RootRouter.swift`
- 아카이브 상단 버튼(#110): `Shared/Features/Archive/Sources/ArchiveInteractor.swift`의 `reloadCrateCount`, `MusicSearch/Screens/Sources/Archive/ArchiveScreenView.swift`의 `crateButton`, 화면 이동 `Shared/App/Sources/Root/RootRouter.swift`의 `routeToCrate` (J)

### 주요 값 및 원문 표현식
- `크레이트 1개, 곡 수 제한 없음, 자동 삭제 없음`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests/CrateUseCaseTests`: 담기, 같은 곡은 처음 항목 유지, 앨범이 다르면 따로 담기, 빼기, 최근에 담은 순 목록, 기록됨 표시, 정식 기록 전환, 중복이면 크레이트에 남음
- `MusicSearch/Platform/Tests/Archive/CrateLocalDataSourceImplTests`: 모든 필드 왕복, 아카이브 기록과 섞이지 않음, 중복·없는·잘못된 ID, 쓸 수 없는 저장소
- `Shared/Core/Data/Archive/Tests/CrateRepositoryImplTests`: DTO ↔ 도메인 변환, 기기 저장소 오류를 도메인 오류로 바꿈
- `CrateInteractorTests`: 목록, 빼기, 미리듣기, 기록·디깅으로 넘기기, 읽기 실패와 다시 시도
- `DiggingInteractorTests`(담기, 연달아 담기, 담은 곡 표시), `ArchiveEditorInteractorTests`(저장하면 크레이트에서 빠짐, 중복이면 남음), `DiggingRoutingTests`
- `ArchiveInteractorTests`(곡 수, 버튼), `DiggingRoutingTests`(아카이브 홈에서 열기, 곡을 빼면 배지도 줄어듦), `CrateBadgeDisplayTests`(0·1·99·100곡)
- 눈으로: `SharedFeatureCrateExample`, `SharedFeatureArchiveExample` 앱

### 비고
- `화면도 유스케이스가 돌려준 최근에 담은 순으로 보인다`
- `배지는 아카이브 홈이 보일 때와 크레이트가 바뀔 때 다시 센다. 읽지 못하면 보이던 수를 그대로 둔다`
- `기록은 저장됐는데 크레이트에서 빼지 못하면 저장 실패로 알리지 않는다. 그 곡은 "기록됨"으로 남아 직접 뺄 수 있다`

### 변경 이력
- `2026-12-26 저장소 규칙이 iOS에서 Shared Data로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 아카이브 탭 상단에 곡 수 배지가 달린 크레이트 버튼 추가(J). OQ-DIG-010 해소 (#110)`
- `2026-12-25 크레이트 화면과 담기·빼기·다시 디깅·정식 기록 연결 구현, 근거 코드 갱신. 규칙은 그대로 (#124)`
- `2026-12-25 같은 곡은 처음 담은 항목 유지, 이미 기록한 곡도 담고 "기록됨" 표시. OQ-DIG-003 해소 (#118)`
- `2026-12-25 제정: 크레이트 하나, 개수 제한·자동 삭제 없음, 기록하거나 직접 빼면 사라짐 (#109, #117)`
</details>
