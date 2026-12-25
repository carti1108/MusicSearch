# [DIG-007] 샘플 원곡 입력

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 기록 시트 (새 기록·수정) | `Shared/Core/Domain/Archive`, `Shared/Core/Data/Archive`, `Shared/Features/ArchiveEditor`, `MusicSearch/Screens/Sources/ArchiveEditor`, `MusicSearch/Platform/Sources/Archive` | 2026-12-25 |

---

## 1. 정책 개요
기록한 곡이 샘플링한 원곡을 사용자가 직접 적어 두고, 디깅할 때 단서로 씁니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[DIG-007-A]** | **입력 위치** | 기록 시트에 `샘플 원곡` 칸을 둔다 |
| **[DIG-007-B]** | **입력 방법** | 사용자가 직접 적는다. 앱이 샘플을 자동으로 찾거나 채우지 않는다. LLM도 쓰지 않는다 |
| **[DIG-007-C]** | **필수 여부** | 선택 입력이다. 비워도 저장할 수 있다. 필수 입력값은 [ARC-001](../ARC/ARC-001-new-track-input-validation.md) 그대로다 |
| **[DIG-007-D]** | **쓰임** | 적어 둔 샘플 원곡은 디깅의 단서 갈래가 된다([DIG-003-C](./DIG-003-clue-digging-flow.md)) |
| **[DIG-007-E]** | **이전 기록** | 이 칸이 생기기 전에 남긴 기록은 비어 있는 채로 둔다 |
| **[DIG-007-F]** | **칸 형식** | `아티스트`와 `곡 제목` **두 칸**으로 나눠 받는다. 칸마다 **최대 100자**다. 한 칸만 적어도 저장한다 |
| **[DIG-007-G]** | **개수** | 기록마다 **하나**만 적는다 |
| **[DIG-007-H]** | **적용 기록** | 곡 기록과 앨범 기록 모두에 둔다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 새 기록과 수정 모두에서 적고 고칠 수 있습니다.
- 100자를 넘긴 칸이 있으면 저장할 때 막고 `입력 오류` 알럿을 띄웁니다. 문구는 [ARC-014](../ARC/ARC-014-archive-system-alerts-and-texts.md)를 따릅니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [ARC-001: 필수 입력값 유효성 검증](../ARC/ARC-001-new-track-input-validation.md) — 저장할 때 검사하는 순서
- [ARC-002: 신규 트랙 기본값](../ARC/ARC-002-default-metadata-values.md)
- [ARC-004: 기록 수정](../ARC/ARC-004-track-edit-mode-handling.md)
- [ARC-020: 기록 시트 닫기 확인](../ARC/ARC-020-editor-dismiss-confirmation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 도메인(#118): `Shared/Core/Domain/Archive/Sources/Entities/SampleSource.swift` (앞뒤 공백을 빼고, 두 칸이 모두 비면 없음), `ArchiveItemDraft.swift` (`sampleArtist`·`sampleTitle`, `sampleSourceLimit`, `validate()`)
- 기록 시트(#118): `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (`sampleArtistChanged`·`sampleTitleChanged`), `Interface/Sources/ArchiveEditorAlert.swift` (`sampleSourceTooLong`), `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift`
- iOS 저장(#118): `MusicSearch/Platform/Sources/Archive/ArchiveSchemaV4.swift` (`sampleArtist`·`sampleTitle`). 도메인 변환은 `Shared/Core/Data/Archive/Sources/DTO/ArchiveItemRecordDTO+Domain.swift`

### 주요 값 및 원문 표현식
- `칸 이름 = 샘플 원곡, 입력칸 = 아티스트 / 곡 제목, 각 100자 이하`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests`: `SampleSourceTests`(빈 칸, 한 칸만, 공백 정리), `ArchiveItemDraftTests`(곡·앨범 저장, 지우기, 100·101자 경계)
- `Shared/Features/ArchiveEditor/Tests/ArchiveEditorInteractorTests`: 저장, 비워 두고 저장, 수정, 100자 초과 알럿, 닫기 확인
- `MusicSearch/Platform/Tests/Archive`: `ArchiveMigrationTests`(이전 기록은 그대로이고 샘플 원곡 없음), `ArchiveLocalDataSourceImplTests`(왕복, 비워서 수정)
- `Shared/Core/Data/Archive/Tests/ArchiveRepositoryImplTests`: 도메인 변환, 한 칸만 적은 샘플 원곡

### 비고
- `없음`

### 변경 이력
- `2026-12-26 도메인 변환이 iOS에서 Shared Data로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 아티스트·곡 제목 두 칸, 각 100자, 기록마다 하나, 곡·앨범 기록 모두. OQ-DIG-002 해소 (#118)`
- `2026-12-25 제정: 기록 시트에 샘플 원곡 칸, 자동 조회·LLM 없음 (#109, #117)`
</details>
