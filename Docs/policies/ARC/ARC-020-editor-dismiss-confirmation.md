# [ARC-020] 기록 시트 닫기 확인

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 기록 시트 (`ArchiveEditor`): 새 기록·수정 모두 | `Shared/Features/ArchiveEditor`, `MusicSearch/Screens` | 2026-12-25 |

---

## 1. 정책 개요
기록 시트를 닫을 때 입력한 내용이 사라지지 않도록 먼저 확인을 받습니다. 기준은 Apple HIG Modality의 "닫기 전에 확인"입니다.

---

## 2. 상세 규칙 및 기준
- **변경 판단 기준**: 시트를 처음 열었을 때의 상태와 비교합니다.
  - 새 기록은 빈 값입니다. 지도에서 미리 채워 열었으면 그 미리 채운 값이 기준입니다.
  - 수정은 저장되어 있던 값이 기준입니다.
- **바뀐 것이 없을 때**: ✕를 누르거나 아래로 쓸어내리면 바로 닫습니다.
- **바뀐 것이 있을 때**: ✕를 누르거나 쓸어내리면 시트를 닫지 않고 아래쪽 확인 창을 띄웁니다.

| 버튼 | 동작 |
| :--- | :--- |
| `저장` | 저장 버튼과 똑같이 동작합니다(ARC-001 검증 → 실패하면 ARC-014 알럿). 저장 버튼이 꺼진 상태(제목이나 아티스트가 빔)면 이 버튼은 보이지 않습니다 |
| `변경 내용 버리기` (빨간색) | 저장하지 않고 닫습니다 |
| `계속 편집` | 확인 창만 닫고 시트에 그대로 남습니다 |

- 문구: 제목 없이, 본문 `작성 중인 내용이 저장되지 않았어요.`

---

## 3. 사용자 인터랙션 및 시스템 동작
- 확인 창은 화면 아래쪽에서 올라오는 액션 시트로 띄웁니다.
- 바뀐 것이 있을 때 `여기서 디깅`([DIG-003-A](../DIG/DIG-003-clue-digging-flow.md))을 눌러도 같은 확인 창을 띄웁니다. `저장`은 저장한 뒤, `변경 내용 버리기`는 버린 뒤 디깅 화면으로 넘어갑니다.
- 저장 중(저장 버튼에 로딩 표시)에는 닫기와 쓸어내리기가 모두 동작하지 않습니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 기존에 저장된 데이터에는 영향이 없습니다.
- **연관 정책 / 안건**:
- [ARC-001: 신규 트랙 입력 검증](./ARC-001-new-track-input-validation.md)
- [ARC-004: 트랙 수정 모드](./ARC-004-track-edit-mode-handling.md)
- [ARC-014: 시스템 알럿 문구](./ARC-014-archive-system-alerts-and-texts.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared: `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (`close()`: 저장 중이면 무시, 처음 연 상태와 같으면 바로 닫기, 다르면 확인 창. 검색에서 열 때 받은 세부장르 제안은 처음 상태에 넣는다), `Shared/Features/ArchiveEditor/Interface/Sources/ArchiveEditorDismissConfirmation.swift` (문구·`canSave`)
- iOS: `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (액션 시트), `MusicSearch/Screens/Sources/Hosting/SheetHostedScreen.swift` (바뀐 내용·저장 중이면 쓸어내리기를 막고 시도를 `closeTapped`로 알림), `MusicSearch/Screens/Sources/Root/RootViewController.swift` (시트 손잡이)

### 주요 값 및 원문 표현식
- `작성 중인 내용이 저장되지 않았어요.`, `저장`, `변경 내용 버리기`, `계속 편집`

### 검증 방법
- `Shared/Features/ArchiveEditor/Tests/ArchiveEditorInteractorTests`: 바뀐 내용 없음 → 바로 닫기, 제목·아티스트 입력 → 저장 포함 확인 창, 제목만 → 저장 없는 확인 창, 처음 값으로 되돌리면 변경 없음, 버리기·계속 편집·저장
- `MusicSearch/Screens/Tests/Hosting/SheetHostedScreenTests`: 쓸어내리기 막기·허용, 시도·닫힘을 닫기 동작으로 알림
- 저장 중 닫기 무시는 저장이 즉시 끝나는 테스트 저장소로는 재현하지 못해 테스트가 없다

### 비고
- 근거: Apple HIG Modality "When necessary, help people avoid data loss by getting confirmation before closing a modal view"

### 변경 이력
- `2026-12-25 여기서 디깅을 누를 때도 같은 확인 창 (#124)`
- `2026-12-15 크레이트 삭제로 미리 채워 여는 경로에서 크레이트 제외`
- `2026-12-07 신규 제정: 기록 시트 닫기 전 확인 (HIG 점검)`
</details>
