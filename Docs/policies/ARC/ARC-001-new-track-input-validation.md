# [ARC-001] 보관함 신규 트랙 필수 입력값 및 유효성 검증

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 트랙 추가/수정 화면 (`AddArchive`, 백엔드 API 연동 대상) | `Features/Archive/AddArchive` | 2026-12-25 |

---

## 1. 정책 개요
사용자가 보관함에 트랙을 직접 등록하거나 기존 트랙 정보를 수정할 때, 데이터 무결성과 저장소 용량 관리를 위해 **필수 입력값과 입력 크기 제한을 검증**합니다.

---

## 2. 상세 규칙 및 기준
| 입력 필드 | 필수 여부 | 유효성 조건 및 제한 | 조건 미충족 시 시스템 동작 |
| :--- | :---: | :--- | :--- |
| **곡 제목** (`title`) | **필수** | 공백 제외 1자 이상 | **[저장] 버튼 비활성화 (Disabled)** |
| **아티스트** (`artist`) | **필수** | 공백 제외 1자 이상 | **[저장] 버튼 비활성화 (Disabled)** |
| **장르** (`genres`) | **필수** | 최소 1개 이상 선택 | 저장 시도 시 차단 및 경고 알럿 노출 |
| **메모** (`memo`) | 선택 | 최대 500자 이하 | 저장 시도 시 차단 및 경고 알럿 노출 |
| **샘플 원곡** (`sampleArtist`, `sampleTitle`) | 선택 | 아티스트·곡 제목 각각 최대 100자 이하([DIG-007](../DIG/DIG-007-sample-source-input.md)) | 저장 시도 시 차단 및 경고 알럿 노출 |
| **커버 이미지** | 선택 | 파일 용량 5MB 이하 | 저장 시도 시 차단 및 경고 알럿 노출 |

---

## 3. 사용자 인터랙션 및 시스템 동작
사용자가 **[저장]** 버튼을 탭했을 때 아래 순서대로 1차 위반 항목에 대해 시스템 알럿을 즉시 띄우고 저장을 중단합니다:

1. **장르 미선택 시**
   > [!WARNING] **입력 오류**
   > - **타이틀**: `입력 오류`
   > - **메시지**: `최소 1개의 장르를 입력해주세요.`
   > - **버튼**: `확인`

2. **메모 500자 초과 시**
   > [!WARNING] **입력 오류**
   > - **타이틀**: `입력 오류`
   > - **메시지**: `메모는 500자를 초과할 수 없습니다.`
   > - **버튼**: `확인`

3. **샘플 원곡 100자 초과 시** (아티스트나 곡 제목 중 하나라도)
   > [!WARNING] **입력 오류**
   > - **타이틀**: `입력 오류`
   > - **메시지**: `샘플 원곡의 아티스트와 곡 제목은 각각 100자를 초과할 수 없습니다.`
   > - **버튼**: `확인`

4. **이미지 5MB 초과 시**
   > [!WARNING] **이미지 오류**
   > - **타이틀**: `이미지 오류`
   > - **메시지**: `이미지 크기는 5MB를 초과할 수 없습니다.`
   > - **버튼**: `확인`

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음 (신규 추가 및 수정 모드 모두 동일하게 적용)
- **연관 정책 / 안건**:
- [ARC-002: 기본 메타데이터 설정](./ARC-002-default-metadata-values.md)
- [ARC-014: 보관함 시스템 알럿 규정](./ARC-014-archive-system-alerts-and-texts.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/AddArchive/Sources/TCA/Views/AddArchiveView.swift:50-51; MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:219-231`
- Shared: `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItemDraft.swift` (`canSave`: 제목·아티스트 공백 제외 1자 이상, `validate()`: 장르 → 메모 → 샘플 원곡 순), `Shared/Features/ArchiveEditor/Sources/ArchiveEditorInteractor.swift`, 문구 `Shared/Features/ArchiveEditor/Interface/Sources/ArchiveEditorAlert.swift` (#41)

### 주요 값 및 원문 표현식
- `곡 제목 비어있지 않음(`title.isEmpty == false`), 아티스트 비어있지 않음(`artist.isEmpty == false`), 장르 최소 1개 이상(`genres.isEmpty == false`), 메모 500자 이하(`memo.count <= 500`), 커버 이미지 용량 5MB 이하(`imageData.count <= 5 * 1024 * 1024`)`

### 검증 방법
- `Shared ArchiveItemDraftTests`: 공백 제목·아티스트, 장르 미선택과 메모 초과가 겹칠 때 장르 우선, 메모 500·501자 경계, 샘플 원곡 칸마다 100·101자 경계
- `Shared ArchiveEditorInteractorTests`: 장르·메모 알럿과 저장 안 함, 저장 버튼 활성

### 비고
- `Shared는 커버 이미지 5MB 검사를 하지 않는다. 새 모델은 iTunes 이미지 주소(artworkURL)를 쓰고, 직접 올리는 이미지는 iOS 작업에서 검사한다`
- `저장 실패 알럿('저장 실패' / '저장 중 문제가 발생했습니다.')은 ARC-014에 없어 기존 iOS 문구를 따랐다`

### 변경 이력
- `2026-12-25 샘플 원곡 100자 검사와 알럿 추가 (#118)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-06 구현 근거 코드·검증 방법 추가: Shared 기록 화면(ArchiveEditor)과 ArchiveItemDraft (#41)`
</details>
