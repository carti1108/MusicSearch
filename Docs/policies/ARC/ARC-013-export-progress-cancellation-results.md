# [ARC-013] Export 진행률 UI 표시, 작업 취소 및 완료 결과 안내

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 내보내기 화면 (`ArchiveFolderDetailView`, `ArchiveFolderDetailFeature`) | `Features/Archive/ArchiveFolderDetail` | 2026-12-25 |

---

## 1. 정책 개요
대량의 음원을 Spotify 플레이리스트로 내보내는 동안 노출되는 **진행 오버레이, 사용자 이탈 시 즉시 취소, 최종 결과 알럿 표시 정책**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 진행 단계 | UI 노출 컴포넌트 | 메시지 / 알럿 규격 |
| :--- | :--- | :--- |
| **내보내기 진행 중** | 반투명 배경 오버레이 + `ProgressView` | `Spotify로 내보내는 중...` (실시간 건수 갱신) |
| **작업 중 이탈/취소** | 화면 뒤로가기 시 자동 취소 | `CancelID.export` 태스크 즉시 취소 |
| **작업 완료** | 시스템 결과 알럿 팝업 | 타이틀: `내보내기 완료`<br/>본문: `성공: {success}곡, 실패: {failed}곡` |
| **작업 실패** | 시스템 실패 알럿 팝업 | 로그인 토큰이 없거나 플레이리스트를 만들지 못해 작업 전체가 멈춘 경우. 완료 알럿을 띄우지 않음<br/>타이틀: `내보내기 실패`<br/>본문: `플레이리스트를 만들지 못했습니다. 잠시 후 다시 시도해 주세요.` |

---

## 3. 사용자 인터랙션 및 시스템 동작
1. 사용자가 내보내기를 시작하면 화면 터치가 차단되며 반투명 오버레이와 로딩 인디케이터가 뜹니다.
2. 모든 청크 전송이 완료되면 결과 알럿이 뜨며, 사용자가 [확인]을 누르면 오버레이가 닫힙니다.
3. 작업 전체가 실패하면 오버레이를 닫고 실패 알럿을 띄우며, 사용자가 [확인]을 누르면 다시 내보낼 수 있는 상태로 돌아갑니다. 일부 곡이나 청크만 실패한 경우는 완료 알럿의 실패 건수로 알립니다 ([ARC-012](./ARC-012-playlist-naming-and-batch-chunks.md)).

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-ARC-005: 플레이리스트 Export 오류 무시 버그](../open-questions.md) (해소됨, 2026-12-25)
- [ARC-014: 시스템 알럿 문구](./ARC-014-archive-system-alerts-and-texts.md)
- [ARC-012: 100곡 청크 전송](./ARC-012-playlist-naming-and-batch-chunks.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/Views/ArchiveFolderDetailView.swift:55-74; MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:124-157`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Sources/ArchiveFolderDetailInteractor.swift` (진행 상태, 완료·실패 알럿, 닫거나 화면을 떠나면 취소), `Shared/Features/ArchiveFolderDetail/Interface/Sources/ArchiveExportState.swift` (#41)
- iOS 화면(#43): `MusicSearch/Screens/Sources/ArchiveFolderDetail/ArchiveFolderDetailScreenView.swift` (진행 오버레이 `내보내는 중 c/t`, 취소 버튼, 완료·실패 알럿)

### 주요 값 및 원문 표현식
- `취소 식별자 CancelID.export`

### 검증 방법
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: 진행 상태, 성공·실패 건수 완료 알럿, 플레이리스트 생성 실패·토큰 없음이면 실패 알럿, 확인 시 대기 상태, 닫으면 스트림 종료
- `MusicSearch/Screens/Tests/Screens/ScreenDisplayTests`: 진행 문구(현재·전체 건수), 대기 중이면 문구 없음

### 비고
- `없음`

### 변경 이력
- `2026-12-25 작업 전체 실패 시 실패 알럿 규칙 추가, OQ-ARC-005 해소 (#111)`
- `2026-12-07 iOS 화면(SwiftUI) 근거 코드 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
