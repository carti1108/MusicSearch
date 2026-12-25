# [ARC-014] 보관함 영역 전체 시스템 얼럿 및 에러 문구 규정

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 보관함 전역 UI (`AddArchive`, `ArchiveFolder`, `ArchiveSearch`) | `Features/Archive` | 2026-12-25 |

---

## 1. 정책 개요
보관함의 모든 서브 기능에서 사용자에게 노출되는 **경고, 에러, 유도 문구를 일관성 있게 표준화**하여 관리합니다.

---

## 2. 상세 규칙 및 기준
| 발생 상황 | 타이틀 | 본문 메시지 | 버튼 |
| :--- | :--- | :--- | :--- |
| **장르 미선택** | `입력 오류` | `최소 1개의 장르를 입력해주세요.` | `확인` |
| **메모 길이 초과** | `입력 오류` | `메모는 500자를 초과할 수 없습니다.` | `확인` |
| **샘플 원곡 길이 초과** (DIG-007) | `입력 오류` | `샘플 원곡의 아티스트와 곡 제목은 각각 100자를 초과할 수 없습니다.` | `확인` |
| **이미지 용량 초과** | `이미지 오류` | `이미지 크기는 5MB를 초과할 수 없습니다.` | `확인` |
| **Spotify 미연동** | `Spotify 연동 필요` | `플레이리스트를 내보내려면 Spotify 로그인이 필요합니다.` | `취소`, `로그인` |
| **내보내기 완료** | `내보내기 완료` | `성공: {success}곡, 실패: {failed}곡` | `확인` |
| **내보내기 실패** (토큰 없음, 플레이리스트 생성 실패) | `내보내기 실패` | `플레이리스트를 만들지 못했습니다. 잠시 후 다시 시도해 주세요.` | `확인` |
| **검색 결과 없음** | (중앙 라벨) | `검색 결과가 없습니다.` | - |
| **기록 시트 닫기 확인** (액션 시트, ARC-020) | (없음) | `작성 중인 내용이 저장되지 않았어요.` | `저장`, `변경 내용 버리기`, `계속 편집` |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 모든 알럿의 확인 버튼을 누르면 알럿이 닫히며 원래 화면 상태를 유지합니다.
- 문구는 임의의 변경 없이 위 표준 문구를 엄격히 준수합니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [COM-002: 전역 에러 알럿 프레젠테이션 표준](../COM/COM-002-global-error-presentation-standard.md)
- [ARC-001: 신규 트랙 입력 검증](./ARC-001-new-track-input-validation.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/AddArchive/Sources/TCA/AddArchiveFeature.swift:220-230; MusicSearch/Features/Archive/ArchiveFolder/Sources/TCA/Views/ArchiveFolderView.swift:52-54`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Interface/Sources/ArchiveFolderDetailAlert.swift` (Spotify 연동 필요, 내보내기 완료·실패 문구) (#41, #111)
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveFolderDetail/ArchiveFolderDetailScreenView.swift`, `MusicSearch/Screens/Sources/ArchiveEditor/ArchiveEditorScreenView.swift` (Shared가 넘긴 알럿 제목·문구·버튼을 그대로 표시)

### 주요 값 및 원문 표현식
- `입력오류: '최소 1개의 장르를 입력해주세요.', 메모초과: '메모는 500자를 초과할 수 없습니다.', 이미지초과: '이미지 크기는 5MB를 초과할 수 없습니다.'`

### 검증 방법
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: 완료 알럿 문구 `성공: 1곡, 실패: 1곡`, 실패 알럿 제목·문구·버튼

### 비고
- `없음`

### 변경 이력
- `2026-12-25 샘플 원곡 길이 초과 문구 추가 (#118)`
- `2026-12-25 내보내기 실패 문구 추가 (#111)`
- `2026-12-07 기록 시트 닫기 확인 문구 추가 (ARC-020)`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
