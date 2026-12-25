# [ARC-011] 폴더 내보내기 방식 (Spotify 플레이리스트 · 목록 공유)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 폴더 상세의 내보내기 (`ArchiveFolderDetail`) | `Shared/Features/ArchiveFolderDetail`, `Shared/Core/Domain/Archive`, `MusicSearch/Screens`, `MusicSearch/Platform` | 2026-12-25 |

---

## 1. 정책 개요
보관함 스마트 폴더의 기록을 밖으로 내보내는 **방식과 방식별 계정 요건**을 규정합니다. 플레이리스트를 직접 만드는 곳은 Spotify뿐이고, 다른 플랫폼을 쓰는 사용자는 곡 목록을 글로 공유합니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규정 내용 | 비고 |
| :--- | :--- | :--- |
| **방식 고르기** | [내보내기]를 누르면 `Spotify`, `목록 공유` 순서의 메뉴를 보인다 | 항목이 없는 폴더와 하위 폴더만 있는 폴더(ARC-007)에는 [내보내기]를 두지 않음 |
| **Spotify** | Spotify Web API로 플레이리스트를 만든다. **유효한 Spotify Access Token 필수** | 플레이리스트를 직접 만드는 플랫폼은 Spotify 하나. 미연동이면 내보내지 않고 연동을 권함 |
| **목록 공유** | 곡 목록을 글로 만들어 시스템 공유 시트로 보낸다. **계정·서버 불필요** | Spotify 연동 여부와 상관없이 동작 |
| **목록 글 형식** | 기록마다 한 줄 `{제목} - {아티스트} {링크}`. 폴더 화면에 보이는 순서대로, 곡·앨범 기록 모두 | 예: `Creep - Radiohead https://open.spotify.com/track/{ID}` |
| **목록 링크** | 설정에서 고른 음악 앱([SET-002](../SET/SET-002-music-app-selection.md)) 하나의 링크. 그 앱의 ID가 있으면 곡·앨범 화면, 없으면 `제목 아티스트` 검색 화면 | [ARC-023](./ARC-023-listen-in-music-app.md)과 같은 링크 규칙 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- [내보내기] → `목록 공유`를 고르면 곧바로 시스템 공유 시트가 열립니다. 로그인 알럿과 진행 오버레이(ARC-013)는 나오지 않습니다.
- [내보내기] → `Spotify`를 골랐을 때 Spotify 계정이 연동되어 있지 않거나 토큰이 만료된 경우 아래의 유도 알럿을 표시합니다:

> [!WARNING] **Spotify 연동 필요**
> - **타이틀**: `Spotify 연동 필요`
> - **메시지**: `플레이리스트를 내보내려면 Spotify 로그인이 필요합니다.`
> - **버튼**: `[취소]` (작업 취소), `[로그인]` (설정 화면의 연동 플로우로 이동)

---

## 4. 예외 및 연관 정책
- **예외 사항**: 제목과 아티스트가 모두 빈 기록은 링크를 만들 수 없어 목록 글에서 뺍니다(ARC-001에 따라 새 기록에는 생기지 않음).
- **연관 정책 / 안건**:
- [OQ-ARC-006: Apple Music 연동 범위 검토](../open-questions.md#oq-arc-006-apple-music-연동-범위-arc-011)
- [SET-001: Spotify 계정 연동 및 해제](../SET/SET-001-spotify-account-connection.md)
- [SET-002: 곡을 열 음악 앱 선택](../SET/SET-002-music-app-selection.md)
- [ARC-012: 플레이리스트 명명 규칙](./ARC-012-playlist-naming-and-batch-chunks.md)
- [ARC-023: 기록에서 음악 앱으로 듣기](./ARC-023-listen-in-music-app.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- `MusicSearch/Features/Archive/ArchiveFolderDetail/Sources/TCA/ArchiveFolderDetailFeature.swift:107-142; MusicSearch/Core/Infrastructure/Spotify/SpotifyPlaylistExportService.swift:12-46`
- 신규 스택: `Shared/Features/ArchiveFolderDetail/Sources/ArchiveFolderDetailInteractor.swift` (미연동이면 `Spotify 연동 필요` 알럿, 로그인 후 내보내기), 포트 `Shared/Core/Domain/Archive/Sources/UseCases/CheckMusicAuthorizationUseCase.swift`·`AuthorizeMusicUseCase.swift`. 구현은 #43 (#41)
- 내보내기 규칙: `Shared/Core/Domain/Archive/Sources/UseCases/ExportPlaylistUseCaseImpl.swift` (Spotify ID 우선, 없으면 검색, 100곡 단위 추가, 스트림 종료 시 취소), 음악 앱 포트 `Shared/Core/Domain/Archive/Sources/Interfaces/Services/MusicPlaylistService.swift`
- iOS 셸(#43): `MusicSearch/Platform/Sources/Music/SpotifyMusicPlaylistServiceImpl.swift` (Spotify 플레이리스트 생성·곡 검색·추가, 실패를 `ExportError`로 변환), `MusicSearch/Platform/Sources/Music/MusicAdapters.swift` (`CheckMusicAuthorizationUseCaseImpl` 토큰 유무, `SpotifyAuthorizeMusicUseCaseImpl` 기존 PKCE 로그인)
- 목록 공유(#112): `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItem+ShareText.swift` (`shareText(linkingTo:)`), `Shared/Features/ArchiveFolderDetail/Interface/Sources/ArchiveFolderDetailViewState.swift` (`musicApp`, `shareText`), `ArchiveFolderDetailInteractor.swift` (내용을 불러올 때마다 고른 앱을 읽음), `MusicSearch/Screens/Sources/ArchiveFolderDetail/ArchiveFolderDetailScreenView.swift` (내보내기 메뉴, `ShareLink`)

### 주요 값 및 원문 표현식
- `플레이리스트 대상 서비스: Spotify Web API 단독`
- `메뉴 항목: Spotify, 목록 공유`
- `목록 한 줄: {제목} - {아티스트} {링크}`

### 검증 방법
- `Shared/Core/Domain/Archive/Tests/ArchiveItemShareTextTests`: ID 있음(곡 화면 링크), ID 없음(검색 링크), 곡·앨범 순서대로 한 줄씩, 빈 폴더면 없음
- `Shared/Features/ArchiveFolderDetail/Tests/ArchiveFolderDetailInteractorTests`: Spotify 미연동에서도 알럿 없이 목록 글 제공, 하위 폴더만 있거나 빈 폴더면 없음, 설정에서 앱을 바꾸면 링크 반영. Spotify 방식은 미연동 시 알럿만 띄우고 내보내지 않음, 취소, 로그인 성공·실패
- `Shared/Core/Domain/Archive/Tests/ExportPlaylistUseCaseTests`: 계정 없음·생성 실패, ID 우선과 검색, 검색 실패 항목 집계, 취소
- `MusicSearch/Platform/Tests/Music/MusicAdapterTests`: 토큰 없음 → 인증 오류, ID를 URI로 바꿔 추가, 요청 실패를 오류로 변환, 연결 확인·로그인

### 비고
- `open-question OQ-ARC-006 관련 (향후 Apple Music MusicKit 추가 지원 여부 확인 중)`

### 변경 이력
- `2026-12-26 내보내기 규칙이 iOS에서 Shared Domain으로 옮겨져 근거 코드·검증 방법 갱신 (규칙 변경 없음)`
- `2026-12-25 수정: 내보내기 방식 고르기(Spotify, 목록 공유) 추가, 목록 공유는 계정 없이 동작. 정책명을 'Spotify 단독 연동 및 인증 전제조건'에서 변경 (#112)`
- `2026-12-07 iOS 셸 Spotify 내보내기·연결 확인·로그인 어댑터 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-12-05 구현 근거 코드·검증 방법 추가: Shared 아카이브 화면 Interactor (#41)`
</details>
