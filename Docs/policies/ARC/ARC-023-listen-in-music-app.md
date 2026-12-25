# [ARC-023] 기록에서 음악 앱으로 듣기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 기록 시트 · 아카이브 길게 누르기 메뉴 | `Shared/Core/Domain/Common`, `Shared/Features`, `MusicSearch/Screens` | 2026-12-25 |

---

## 1. 정책 개요
아카이브 기록(곡·앨범)을 설정에서 고른 음악 앱([SET-002](../SET/SET-002-music-app-selection.md))으로 바로 엽니다. 곡·앨범 화면으로 가는 링크를 만들 수 없으면 그 앱의 검색 화면으로 보냅니다. 고른 앱 말고 다른 앱(YouTube Music·멜론 포함)으로도 열 수 있습니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **앱** | 설정에서 고른 앱 하나로 연다. 버튼 이름은 `{앱 이름}에서 듣기` (예: `Spotify에서 듣기`) |
| **다른 앱에서 듣기** | 기본 버튼 옆 `다른 앱에서 듣기` 메뉴. 고른 앱을 뺀 나머지를 Spotify → Apple Music → YouTube Music → 멜론 순서로 보이고, 항목 이름은 `{앱 이름}에서 듣기`. 설정의 앱 선택지(SET-002)는 그대로 |
| **곡·앨범 링크** | 기록에 그 앱의 ID가 있으면 곡·앨범 화면을 연다. Apple Music은 iTunes ID, Spotify는 Spotify ID가 있을 때만. YouTube Music·멜론은 ID가 없어 항상 검색 |
| **검색 링크** | ID가 없으면 그 앱의 검색 화면을 `제목 아티스트`로 연다. 직접 입력한 기록도 같다 |
| **위치** | ① 기록 시트 위쪽 (새 기록·수정 모두, 제목과 아티스트가 둘 다 비면 숨김), 다른 앱 메뉴는 버튼 옆 ② 아카이브 길게 누르기 메뉴 맨 위, 다른 앱은 그 아래 하위 메뉴 |
| **앱 추가** | 앱마다 링크 규칙을 하나씩 둔다. 앱을 늘릴 때는 규칙 하나를 더한다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 버튼이나 메뉴 항목을 누르면 고른 앱의 곡·앨범 화면, 또는 검색 화면이 열립니다.
- 기록 시트에서 연 뒤 돌아와도 고치던 내용은 그대로입니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 고른 앱이 기기에 없으면 웹(브라우저)으로 열립니다. 멜론 검색은 앱이 있어도 모바일 웹으로 열립니다(멜론 앱 링크는 `/link/*` 경로만 받음).
- **연관 정책 / 안건**:
- [SET-002: 곡을 열 음악 앱 선택](../SET/SET-002-music-app-selection.md)
- [ARC-004: 기록 수정](./ARC-004-track-edit-mode-handling.md)
- [ARC-005: 즉시 삭제](./ARC-005-swipe-immediate-deletion.md) — 길게 누르기 메뉴 순서
- [ADR-0013: 고른 음악 앱 기준 링크](../../adr/ADR-0013-music-app-links-and-optional-artwork.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared Domain: `Shared/Core/Domain/Common/Sources/Entities/ListenLink.swift` (`ListenTarget`, `ListenService.listenLink(for:)`, `MusicApp.listenLink(for:)`, 앱별 규칙 `SpotifyLinkRule`·`AppleMusicLinkRule`·`YouTubeMusicLinkRule`·`MelonLinkRule`, UTF-8 인코딩), `Shared/Core/Domain/Archive/Sources/Entities/ArchiveItem+ListenTarget.swift` (곡 기록은 곡, 앨범 기록은 앨범)
- Shared 화면: `Shared/Features/ArchiveEditor` (`musicApp`, `listenLink`), `Shared/Features/Archive` (화면이 보일 때마다 고른 앱을 읽음)
- iOS 화면: `MusicSearch/Screens/Sources/Common/MusicAppDisplay.swift` (앱 이름·`{앱 이름}에서 듣기`·다른 앱 목록), `ArchiveEditor/ArchiveEditorScreenView.swift` (시트 위쪽 버튼), `Archive/ArchiveItemViews.swift`·`ArchiveCarouselScreen.swift`·`ArchiveScreenView.swift` (길게 누르기 메뉴, 리스트 보기에도 같은 메뉴)

### 주요 값 및 원문 표현식
- `버튼 이름 = {앱 이름}에서 듣기, 검색어 = 제목 아티스트`
- `Apple Music: https://music.apple.com/song/{iTunes ID}, /album/{iTunes ID}, /search?term=`
- `Spotify: https://open.spotify.com/track/{ID}, /album/{ID}, /search/{검색어}`
- `YouTube Music: https://music.youtube.com/search?q={검색어}` (앱 링크 전 경로, 2026-12-16 확인)
- `멜론: https://m2.melon.com/search/index.htm?kwd={검색어}` (모바일 웹, 2026-12-16 확인)
- `국가 코드 없는 Apple Music 주소는 지역 주소로 넘어감(2026-12-15 확인: music.apple.com/song/1679849823 → 301 /us/song/...)`

### 검증 방법
- `Shared/Core/Domain/Common/Tests/ListenLinkTests`: YouTube Music·멜론 검색 링크, 앱별 곡·앨범 링크, ID 없으면 검색 링크, 한글·기호 인코딩, 공백 정리, 제목·아티스트 모두 비면 없음
- `Shared/Features/ArchiveEditor/Tests/ArchiveEditorInteractorTests`: 고른 앱 곡 링크, 새 기록 검색 링크, 비었을 때 없음
- `Shared/Features/Archive/Tests/ArchiveInteractorTests`: 고른 앱 표시, 설정에서 바꾸면 다시 나타날 때 반영

### 비고
- `platformIDs의 itunes·spotify 키는 곡 기록이면 곡 ID, 앨범 기록이면 앨범 ID다. 디깅에서 연결한 외부 발매 ID는 이 키에 넣지 않고 "{출처}.release" 키(PlatformIDKey.release(provider:))에 따로 넣는다. 듣기 링크는 이 키를 읽지 않는다 (#118, PlatformIDKeyTests)`
- `설정 선택지(SET-002)·서버 app 값은 MusicApp, 듣기 링크 대상은 ListenService로 나눈다`

### 변경 이력
- `2026-12-25 외부 발매 ID 키 구분을 비고에 추가 (규칙 변경 없음, #118)`
- `2026-12-15 제정: 기록 시트·길게 누르기 메뉴에서 고른 음악 앱으로 듣기, ID 없으면 검색 링크 (#77)`
- `2026-12-16 수정: 다른 앱에서 듣기 메뉴(Spotify·Apple Music·YouTube Music·멜론) 추가`

</details>
