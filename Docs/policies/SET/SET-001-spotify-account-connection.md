# [SET-001] Spotify 계정 연동 및 연동 해제 동작

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 설정 화면 (탭바 세 번째 탭 '설정') | Shared `Features/Settings`, iOS 설정 화면 | 2026-12-14 |

---

## 1. 정책 개요
설정 화면에서 사용자가 **Spotify OAuth 계정을 연동하거나, 별도 확인 없이 즉시 연동을 해제하여 토큰을 파기**하는 인터랙션 규정을 정의합니다.

---

## 2. 상세 규칙 및 기준
| 계정 연동 상태 | 화면 노출 UI 컴포넌트 | 탭 시 동작 |
| :--- | :--- | :--- |
| **미연동 (`disconnected`)** | `Spotify 연결` 버튼 | Spotify 웹 OAuth 인증 웹뷰 오픈. 연결하는 동안 버튼을 막는다 |
| **연동 완료 (`connected`)** | Spotify **닉네임**과 **`연결됨`** 글자(흑백 디자인 토큰), `연결 해제` 버튼 | 정보 표시만 |
| **연동 해제 탭 시** | 즉시 토큰 파기 후 **미연동 상태로 복귀** | **확인 팝업 없이 즉시 해제** |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 연동 성공 시 `연결됨`과 닉네임이 바로 보입니다. 닉네임은 Spotify 프로필(`/v1/me`의 `display_name`)에서 받습니다.
- [연동 해제] 버튼을 탭하면 지체 없이 계정 토큰이 삭제되고 미연동 상태로 리셋됩니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 토큰이 있는데 프로필(닉네임) 조회에 실패하거나 닉네임이 비어 있으면 닉네임 없이 `연결됨`만 표시한다(연결 상태는 토큰 유무로 정한다). 로그인을 취소하거나 실패하면 미연동 그대로 둔다
- **연관 정책 / 안건**:
- [OQ-SET-001: 일반 설정 항목 부재 검토](../open-questions.md#oq-set-001-설정-화면-일반-설정-항목-부재-set-001)
- [ARC-011: Spotify 플레이리스트 내보내기 연동](../ARC/ARC-011-spotify-exclusive-playlist-export.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared: `Shared/Features/Settings/Sources/SettingsInteractor.swift` (연결 상태·연결·해제), `Shared/Core/Domain/Archive/Sources/UseCases/DisconnectMusicUseCase.swift`, `FetchMusicAccountNameUseCase.swift`
- iOS: `MusicSearch/Screens/Sources/Settings/SettingsScreenView.swift`, `MusicSearch/Platform/Sources/Music/MusicAdapters.swift` (토큰 파기, `/v1/me` 닉네임)

### 주요 값 및 원문 표현식
- `해당 없음`

### 검증 방법
- `Shared SettingsInteractorTests: 미연결·연결됨(닉네임 있음/조회 실패)·연결·즉시 해제`
- `MusicSearch/Platform/Tests/Music/MusicAdapterTests: 해제 시 토큰 파기, 닉네임 응답 해석`

### 비고
- `OQ-SET-001: 첫 버전은 음악 앱 선택과 Spotify 연결 두 항목만 둔다 (#59)`

### 변경 이력
- `2026-12-14 새 앱 셸 설정 탭(아카이브 · 지도 · 설정): 프로필 사진·녹색 뱃지 대신 닉네임과 흑백 '연결됨', 닉네임 조회 실패 시 미연동이 아니라 '연결됨'만 표시, 근거 코드 갱신 (#59)`
- `2026-10-15 코드베이스 scan 기반 초기 등록`
- `2026-10-25 디자인 시스템 이전에 따른 근거 코드 위치 갱신 (규칙 변경 없음)`
</details>
