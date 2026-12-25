# [ARC-012] 플레이리스트 생성 명명 규칙 및 100곡 청크 전송

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 내보내기 UseCase (`ExportPlaylistUseCaseImpl`, `ArchiveFolderDetailFeature`) | `Features/Archive/Shared/Domain` | 2026-12-25 |

---

## 1. 정책 개요
Spotify에 신규 플레이리스트를 생성할 때의 **자동 네이밍 포맷과 대량 트랙 전송을 위한 100곡 분할(Chunking) 네트워크 전송 규격**을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규격 및 규칙 | 예시 |
| :--- | :--- | :--- |
| **플레이리스트 이름** | `MusicSearch Archive - {폴더명}` | `MusicSearch Archive - 2024년 발매` |
| **트랙 전송 청크 크기** | **최대 100곡 단위 분할** | 250곡 내보내기 시 100곡 + 100곡 + 50곡으로 3회 분할 호출 |
| **플랫폼 ID 누락 곡** | Spotify 검색 API로 음원 URI 즉석 탐색 후 추가 | 매칭 실패 곡은 `failedTracks`에 수집 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 분할 전송 중 일부 곡 추가가 실패하더라도 전체 작업을 중단하지 않고 다음 청크를 계속 진행합니다. 청크 하나를 더하지 못하면 그 청크의 곡을 모두 실패로 셉니다.
- 실패한 곡은 누적 집계되어 최종 완료 알럿에 실패 건수로 반영됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 플랫폼 ID가 없는 수기 등록 곡은 제목/가수로 Spotify URI 검색 시도 후 실패 시 failedTracks에 적재
- **연관 정책 / 안건**:
- [ARC-011: Spotify 단독 연동](./ARC-011-spotify-exclusive-playlist-export.md)
- [ARC-013: 진행률 및 완료 안내](./ARC-013-export-progress-cancellation-results.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:122-124; MusicSearch/Features/Archive/Shared/Domain/Sources/ExportPlaylistUseCaseImpl.swift:45-71`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Sources/ArchiveFolderDetailInteractor.swift` (이름 `MusicSearch Archive - {폴더명}`), 포트 `Shared/Core/Domain/Archive/Sources/UseCases/ExportPlaylistUseCase.swift`. 청크 전송은 플랫폼 구현(#43) (#41)
- iOS 구현: `MusicSearch/Platform/Sources/Music/ExportPlaylistUseCaseImpl.swift` (100곡마다 추가, 실패한 청크는 실패 건수에 더하고 계속) (#43, #111)

### 주요 값 및 원문 표현식
- `플레이리스트 이름 포맷 'MusicSearch Archive - \(title)', 청크 크기 100곡 단위`

### 검증 방법
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: 폴더 이름으로 플레이리스트 요청
- `MusicSearch/Platform/Tests/Music/MusicAdapterTests` (`ExportPlaylistUseCaseImplTests`): 150곡에서 첫 청크·마지막 청크가 실패해도 나머지를 보내고 실패 건수에 더함

### 비고
- `없음`

### 변경 이력
- `2026-12-25 실패한 청크를 세는 기준 명시, iOS 구현이 청크 실패 때 작업을 끝내던 문제 수정 (#111)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
