# [ARC-011] Spotify 단독 연동 및 인증 전제조건

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 플레이리스트 내보내기 (`ArchiveFolderDetailFeature`, `SpotifyPlaylistExportService`) | `Features/Archive/ArchiveFolderDetail` | 2026-12-07 |

---

## 1. 정책 개요
보관함 스마트 폴더의 트랙들을 외부 음원 스트리밍 서비스로 내보낼 때의 **지원 플랫폼 범위 및 사전 사용자 인증 요건**을 규정합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규정 내용 | 비고 |
| :--- | :--- | :--- |
| **지원 플랫폼** | **Spotify Web API 단독 지원** | Apple Music 등 타 플랫폼 미지원 |
| **사전 인증 요건** | **유효한 Spotify Access Token 보유 필수** | 미연동 시 내보내기 즉시 차단 |

---

## 3. 사용자 인터랙션 및 시스템 동작
사용자가 폴더 상세 화면에서 [내보내기] 버튼을 눌렀을 때, Spotify 계정이 연동되어 있지 않거나 토큰이 만료된 경우 아래의 유도 알럿을 표시합니다:

> [!WARNING] **Spotify 연동 필요**
> - **타이틀**: `Spotify 연동 필요`
> - **메시지**: `플레이리스트를 내보내려면 Spotify 로그인이 필요합니다.`
> - **버튼**: `[취소]` (작업 취소), `[로그인]` (설정 화면의 연동 플로우로 이동)

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음
- **연관 정책 / 안건**:
- [OQ-ARC-006: Apple Music 연동 범위 검토](../open-questions.md#oq-arc-006-apple-music-연동-범위-arc-011)
- [SET-001: Spotify 계정 연동 및 해제](../SET/SET-001-spotify-account-connection.md)
- [ARC-012: 플레이리스트 명명 규칙](./ARC-012-playlist-naming-and-batch-chunks.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:107-142; MusicSearch/Core/Infrastructure/Spotify/SpotifyPlaylistExportService.swift:12-46`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Sources/ArchiveFolderDetailInteractor.swift` (미연동이면 `Spotify 연동 필요` 알럿, 로그인 후 내보내기), 포트 `Shared/Core/Domain/Archive/Sources/UseCases/CheckMusicAuthorizationUseCase.swift`·`AuthorizeMusicUseCase.swift`. 구현은 #43 (#41)
- iOS 셸(#43): `MusicSearch/Platform/Sources/Music/ExportPlaylistUseCaseImpl.swift` (Spotify ID 우선, 없으면 검색, 100곡 단위 추가, 스트림 종료 시 취소), `MusicSearch/Platform/Sources/Music/MusicAdapters.swift` (`CheckMusicAuthorizationUseCaseImpl` 토큰 유무, `SpotifyAuthorizeMusicUseCaseImpl` 기존 PKCE 로그인)

### 주요 값 및 원문 표현식
- `대상 서비스: Spotify Web API 단독`

### 검증 방법
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: 미연동 시 알럿만 띄우고 내보내지 않음, 취소, 로그인 성공·실패
- `MusicSearch/Platform/Tests/Music/MusicAdapterTests`: 토큰 없음 → 인증 오류, ID·검색 URI 추가, 검색 실패 항목 집계, 생성 실패, 연결 확인·로그인

### 비고
- `open-question OQ-ARC-006 관련 (향후 Apple Music MusicKit 추가 지원 여부 확인 중)`

### 변경 이력
- `2026-12-07 iOS 셸 Spotify 내보내기·연결 확인·로그인 어댑터 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
