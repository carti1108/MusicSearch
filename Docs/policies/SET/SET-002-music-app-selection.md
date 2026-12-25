# [SET-002] 곡을 열 음악 앱 선택

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 설정 화면, 날씨·디깅 추천 요청 (`app` 파라미터) | Shared `Features/Settings`, `MusicSearch-Back` (`:domain`, `:api`) | 2026-12-14 |

---

## 1. 정책 개요
사용자가 설정에서 **곡을 열 음악 앱**을 고르면, 추천 곡의 링크와 이미지가 그 앱을 기준으로 만들어집니다. 앱 선택에는 **로그인이 필요 없습니다.** 링크는 기기에 설치된 앱을 열 뿐이고, 재생은 그 앱의 로그인 상태를 따릅니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **선택지** | `spotify`(Spotify), `apple-music`(Apple Music). 서버의 앱 목록 하나(`MusicApp`)에 항목을 추가해 늘린다 |
| **기본값** | **Spotify**. 설정에서 바꾸기 전까지, 그리고 요청에 `app`이 없으면 Spotify로 본다 |
| **저장** | 선택은 **기기에만** 저장한다. 서버는 저장하지 않고 요청마다 `app` 쿼리 파라미터로만 받는다 |
| **요청** | 날씨 `GET /api/v1/curation/weather?...&app=spotify`, 디깅 `GET /api/v1/curation/similar?...&app=spotify`. 목록에 없는 값은 `INVALID_REQUEST` ([COM-008](../COM/COM-008-bff-api-error-response.md)) |
| **로그인** | 요구하지 않는다. Spotify 계정 연동([SET-001](./SET-001-spotify-account-connection.md))은 플레이리스트 내보내기([ARC-011](../ARC/ARC-011-spotify-exclusive-playlist-export.md)) 전용으로 그대로 둔다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 설정에서 앱을 바꾸면 다음 추천 요청부터 그 앱 기준의 링크·이미지로 응답합니다(이미 받은 목록은 다시 요청할 때 바뀜).
- 곡을 탭하면 고른 앱의 곡 화면이, 곡을 찾지 못했으면 그 앱의 검색 화면이 열립니다 ([CHT-010](../CHT/CHT-010-item-selection-spotify-deeplink.md)).
- 아카이브 기록의 `{앱 이름}에서 듣기`도 고른 앱으로 엽니다 ([ARC-023](../ARC/ARC-023-listen-in-music-app.md)).

---

## 4. 예외 및 연관 정책
- **예외 사항**: 고른 앱이 기기에 없으면 링크가 웹(브라우저)으로 열립니다.
- **연관 정책 / 안건**:
- [CHT-010: 곡 링크(고른 음악 앱 기준)](../CHT/CHT-010-item-selection-spotify-deeplink.md)
- [WTR-011: 곡 이미지·링크 보강](../WTR/WTR-011-spotify-metadata-enrichment.md)
- [WTR-005: 날씨 추천 응답 스키마](../WTR/WTR-005-track-fetch-and-metadata-enrichment.md)
- [ARC-023: 기록에서 음악 앱으로 듣기](../ARC/ARC-023-listen-in-music-app.md)
- [ADR-0013: 고른 음악 앱 기준 링크와 교체 가능한 이미지 출처](../../adr/ADR-0013-music-app-links-and-optional-artwork.md)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- BFF: `domain/src/main/kotlin/com/musicsearch/back/domain/track/MusicApp.kt` (앱 목록, 기본값, 요청 값 해석), `api/.../curation/WeatherCurationController.kt`, `SimilarTracksController.kt` (`app` 파라미터)
- 설정 화면(#59): Shared `Shared/Features/Settings/Sources/SettingsInteractor.swift` (선택지·저장 요청), `Shared/Core/Domain/Archive/Sources/UseCases/FetchSelectedMusicAppUseCase.swift`·`SaveSelectedMusicAppUseCase.swift`, iOS `MusicSearch/Screens/Sources/Settings/SettingsScreenView.swift`
- iOS 저장·요청: `MusicSearch/Core/Domain/Entities/MusicApp.swift` (서버 값), `MusicSearch/Core/Infrastructure/Common/MusicAppPreferenceRepositoryImpl.swift` (UserDefaults, 모르는 값은 Spotify), `WeatherCurationRepositoryImpl.swift`·`SimilarTracksRepositoryImpl.swift` (요청마다 `app`)
- iOS 셸(#43, #59): `MusicSearch/Platform/Sources/Music/MusicAdapters.swift` `MusicAppPreferenceImpl` (기존 `MusicAppPreferenceRepository`와 Shared `MusicApp` 사이 변환, 읽기·저장)

### 주요 값 및 원문 표현식
- `app = spotify | apple-music, 기본 spotify`

### 검증 방법
- `api WeatherCurationApiTests, SimilarTracksApiTests: app 생략 시 spotify, 모르는 값은 400 INVALID_REQUEST`
- `Shared SettingsInteractorTests, iOS MusicAppPreferenceRepositoryImplTests, WeatherCurationRequestTests, SimilarTracksDataTests: 저장·기본값·요청 app 값`
- `MusicSearch/Platform/Tests/Music/MusicAdapterTests` `MusicAppPreferenceImplTests`: Spotify·Apple Music 변환

### 비고
- `국내 음악 앱(멜론 등)은 첫 버전에서 제외`

### 변경 이력
- `2026-12-26 설정 화면의 읽기·저장을 UseCase로 감싸 근거 코드 갱신 (규칙 변경 없음)`
- `2026-12-15 아카이브 기록 듣기(ARC-023)에서도 고른 앱을 쓴다 (규칙 변경 없음, #77)`
- `2026-12-14 새 앱 셸 설정 화면 근거 코드로 갱신 (규칙 변경 없음, #59)`
- `2026-12-07 iOS 셸 음악 앱 선택 어댑터 근거 코드·검증 방법 추가 (규칙 변경 없음, #43)`
- `2026-10-27 신설 (앱의 목표를 "사용자가 고른 음악 앱으로 연결"로 정하며, ADR-0013)`
- `2026-10-27 iOS 설정 화면·저장소·요청 구현 반영 (규칙 변경 없음)`
</details>
