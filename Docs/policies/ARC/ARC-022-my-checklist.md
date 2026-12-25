# [ARC-022] 내 체크리스트

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 설정 탭 · 기록 시트 · 필터 시트 | `Shared/Core/Domain/Archive`, `Shared/Features`, `MusicSearch/Screens`, `MusicSearch/Platform` | 2026-12-15 |

---

## 1. 정책 개요
사용자가 직접 정한 체크 항목으로 기록을 표시합니다. 항목 목록은 설정 탭의 **내 체크리스트**에서 관리하고, 기록 시트에서는 칩 하나를 눌러 켜고 끕니다. 필터 시트에서 체크로 기록을 거를 수 있습니다. 고정 3개였던 곡 전개 평가(인트로가 좋음 / 중반까지 좋음 / 끝까지 좋음)를 대신합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **항목** | 사용자가 만든 체크 항목 목록. 개수 제한은 없다. 이름은 앞뒤 공백을 뺀 길이가 **1자 이상 20자 이하**. 대소문자·공백만 다른 같은 이름은 추가·이름 바꾸기 모두 막는다 |
| **기본 항목** | 처음에는 `인트로` · `1분까지` · `끝까지` 3개가 이 순서로 들어 있다. 이름을 바꾸거나 지울 수 있다 |
| **관리** | 설정 탭 → **내 체크리스트**에서 추가, 이름 바꾸기, 순서 바꾸기(끌어서), 삭제를 한다 |
| **삭제** | 확인 창을 띄운다. 지우면 모든 기록과 걸려 있던 필터 조건에서 그 체크가 함께 빠진다 |
| **이름 바꾸기** | 기록에는 항목 ID를 저장한다. 이름을 바꿔도 기존 체크가 그대로 따라간다 |
| **기록 시트** | 체크 항목을 순서대로 칩으로 보인다. 누르면 켜고 다시 누르면 끈다. 곡·앨범 모두에 보인다. 칩이 많으면 여러 줄로 넘어간다. 항목이 0개면 구역을 숨긴다 |
| **새 기록 기본값** | 모든 체크가 꺼져 있다([ARC-002](./ARC-002-default-metadata-values.md)) |
| **필터 시트** | 체크 칩을 둔다. 여러 개 고르면 **모두 켜진 기록만(AND)** 남는다. 종류·발매 형태·장르·태그 조건과도 AND로 묶는다([ARC-009](./ARC-009-multi-genre-filter-and-condition.md)). 칩이 많으면 여러 줄로 넘어간다. 항목이 0개면 숨긴다 |
| **저장** | 항목 목록(ID·이름·순서)은 기기에 저장한다. 기록의 체크는 켠 항목 ID 목록으로 기록과 함께 저장한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 이름은 목록의 줄에서 바로 쓴다. 키보드 완료로 저장하고, 새 줄이면 다음 새 줄을 이어서 연다.
- 이름이 비었으면 저장하지 않고 입력을 닫는다(이름 바꾸기면 원래 이름 유지).
- 20자를 넘으면 `20자까지 쓸 수 있어요`, 같은 이름이 있으면 `이미 있는 이름이에요`를 줄 아래에 보이고 저장하지 않는다. 다른 곳을 누르면 맞는 이름만 저장하고 입력을 닫는다.
- 삭제 확인 창: 본문 `'{이름}' 체크를 지우면 모든 기록에서 이 체크가 사라져요`, 버튼 [지우기] / [취소].

---

## 4. 예외 및 연관 정책
- **기존 기록**: 지금 저장된 곡 전개 값(인트로가 좋음·중반까지 좋음·끝까지 좋음)은 기본 항목 `인트로`·`1분까지`·`끝까지`의 체크로 옮긴다. 꺼져 있던 값은 체크 없이 옮긴다.
- **없는 항목 ID**: 기록에 남은 ID가 항목 목록에 없으면 보이지도, 필터에 걸리지도 않는다.
- **연관 정책 / 안건**:
- [ARC-002: 기본 메타데이터 값](./ARC-002-default-metadata-values.md)
- [ARC-009: 필터 시트](./ARC-009-multi-genre-filter-and-condition.md)
- [ARC-017: 자유 태그](./ARC-017-custom-tagging-system.md) — 태그는 기록마다 적는 자유 글자, 체크는 모든 기록 시트에 늘 떠 있는 고정 기준이다
- [SET-001: 설정 탭](../SET/SET-001-spotify-account-connection.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared Domain: `Shared/Core/Domain/Archive/Sources/Entities/Checklist.swift` (기본 항목, 이름 1~20자·중복 규칙, 추가·이름 바꾸기·옮기기·지우기, `keepingKnown`), `ArchiveItem.swift`·`ArchiveItemDraft.swift` (`checkIDs`), `ArchiveListFilter.swift` (`togglingCheck`, AND, `keepingChecks(in:)`), `Interfaces/Services/ChecklistPreference.swift`, `UseCases/FetchChecklistUseCase.swift` (저장값 없으면 기본 항목), `UseCases/SaveChecklistUseCase.swift`
- Shared 화면: `Shared/Features/MyChecklist/` (내 체크리스트 RIB, 바꿀 때마다 저장), `Shared/Features/Settings/Sources/SettingsInteractor.swift` (`checklistTapped`), `Shared/App/Sources/Root/RootRouter.swift` (`routeToMyChecklist`, 시트), `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift` (`checkToggled`, 목록에 없는 항목은 무시), `Shared/Features/Archive/Sources/ArchiveInteractor.swift` (화면이 보일 때마다 목록을 읽고 지운 항목 조건을 뺌)
- iOS 저장: `MusicSearch/Platform/Sources/Archive/ChecklistPreferenceImpl.swift` (UserDefaults JSON, 읽을 수 없으면 저장값 없음), `ArchiveSchemaV3.swift` (`checkIDs` 추가, V2 → V3 이전에서 곡 전개 값을 기본 항목 ID로 옮김), `ArchiveRecord+DTO.swift`
- iOS 화면: `MusicSearch/Screens/Sources/MyChecklist/` (미리알림처럼 줄을 누르면 그 자리에서 고치고 맨 아래 새 줄에 바로 쓰는 목록, 지우기 확인), `Settings/SettingsScreenView.swift` ('기록' 구역의 내 체크리스트 줄), `ArchiveEditor/ArchiveEditorScreenView.swift` (체크 칩, 여러 줄), `Archive/ArchiveScreenView.swift` (필터 시트 체크 칩)
- 지운 항목: 기록에 남은 ID를 바로 지우지 않고, 목록에 없는 ID는 기록 시트·필터에서 보이지도 걸리지도 않게 한다. 새 항목 ID는 매번 새로 만들어 지운 ID가 다시 살아나지 않는다

### 주요 값 및 원문 표현식
- `내 체크리스트`, `인트로`, `1분까지`, `끝까지`, `이미 있는 이름이에요`, `지우기`, `취소`
- 이름 길이: 앞뒤 공백 제외 1자 이상 20자 이하

### 검증 방법
- `Shared/Core/Domain/Archive/Tests/ChecklistTests`: 기본 항목, 공백 정리, 빈 이름, 20자 받음·21자 거부, 대소문자·공백 중복, 이름 바꾸기, 옮기기, 지우기, 모르는 ID 거르기
- `ChecklistUseCaseTests`: 저장값 없으면 기본 항목, 빈 목록 유지, 저장
- `ArchiveListFilterTests`: 체크 AND, 다시 누르면 빠짐, 지운 항목 조건 빼기, 다른 조건을 바꿔도 체크 유지
- `Shared/Features/MyChecklist/Tests/MyChecklistInteractorTests`: 추가·이어서 새 줄 열기·빈 이름은 저장 없이 닫기·중복 막기·다른 곳을 누르면 맞는 이름만 저장·이름 바꾸기·옮기기·지우기 확인·완료
- `ArchiveEditorInteractorTests`: 체크 항목 표시, 켜고 끄기, 목록에 없는 항목 무시, 저장
- `ArchiveInteractorTests`: 필터 시트 체크 표시, 지운 항목 조건 빼기
- `SettingsInteractorTests`·`RootRoutingTests`: 내 체크리스트 열기·완료·뒤로가기
- `MusicSearch/Platform/Tests/Archive/ArchiveMigrationTests`: V1·V2 곡 전개 값을 기본 체크로 옮김. `ChecklistPreferenceImplTests`: 저장·읽기·깨진 값
- `MusicSearch/Screens/Tests/Screens/MyChecklistDisplayTests`: 지우기 확인·중복 안내 문구
- 시뮬레이터: `SharedFeatureMyChecklistExample`에서 기본 항목 3개 목록, 줄을 눌러 그 자리에서 고치기, 이름을 지우고 완료하면 원래 이름 유지, 새 줄에 쓰고 완료하면 추가되고 다음 새 줄이 열리는 것을 확인

### 변경 이력
- `2026-12-26 저장 변환 파일 이름이 바뀌어 근거 코드 갱신 (규칙 변경 없음)`
- `2026-12-15 제정: 곡 전개 평가 3개를 사용자 체크리스트로 대체, 설정 탭에서 관리, 개수 제한 없음`
- `2026-12-15 수정: 이름 입력을 알럿에서 목록 줄 안 입력으로 바꿈(완료로 저장·다음 새 줄, 빈 이름은 닫기, 20자 안내 문구 추가)`

</details>
