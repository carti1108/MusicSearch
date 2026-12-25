# [SRC-013] 음악 인식으로 곡 찾기

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 곡·앨범 검색 화면, 음악 인식 화면 | `Shared/Core/Domain/Search`, `Shared/Features/MusicRecognition`, `Shared/Features/Search`, `Shared/App`, `MusicSearch/Screens` | 2026-12-25 |

---

## 1. 정책 개요
주변에서 나오는 음악을 마이크로 듣고 곡을 찾아, 그 곡으로 채운 기록 시트를 엽니다. 곡 이름을 몰라도 기록할 수 있게 하는 입력 방법이며, 저장 규칙은 검색에서 고른 곡과 같습니다.

---

## 2. 상세 규칙 및 기준
| 규격 ID | 항목 | 규칙 |
| :--- | :--- | :--- |
| **[SRC-013-A]** | **진입 위치** | 곡·앨범 검색 화면의 검색창 오른쪽 마이크 버튼. 누르면 음악 인식 화면이 검색 화면 위에 쌓이고 **바로 듣기 시작**한다 |
| **[SRC-013-B]** | **인식기가 없는 플랫폼** | 마이크 버튼을 보이지 않는다. 눌러도 되지 않는 버튼을 두지 않는다 |
| **[SRC-013-C]** | **듣는 시간 상한** | 한 번에 **15초**. 15초가 되면 듣기를 멈추고 못 찾은 것으로 본다 |
| **[SRC-013-D]** | **멈추기** | 듣는 중과 검색 중에 [취소]를 누르면 멈추고 [듣기 시작]이 있는 처음 상태로 돌아간다. 화면을 닫아도 멈춘다. 멈춘 뒤 저절로 다시 듣지 않는다 |
| **[SRC-013-E]** | **곡 검색** | 인식한 `제목 아티스트`로 외부 검색([ARC-010](../ARC/ARC-010-search-debounce-and-query-limits.md))을 바로 1회 부른다. **곡 결과만** 후보로 보이고 앨범 결과는 보이지 않는다 |
| **[SRC-013-F]** | **고르기** | 후보가 하나여도 자동으로 고르지 않는다. 앨범이 다르면 다른 기록이므로([ARC-003-A](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md)) 사용자가 고른다. 고르면 그 곡으로 채운 새 기록 시트를 열고 세부장르를 제안받는다([REC-001-E](../REC/REC-001-recommendation-engine.md)). 같은 기록이 있으면 그 기록의 편집 화면을 연다([ARC-003-B](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md)) |
| **[SRC-013-G]** | **기록 뒤** | 저장하거나 닫으면 기록 시트만 내려가고 후보 목록에 남는다. [다시 듣기]로 다음 곡을 찾는다 |
| **[SRC-013-H]** | **다시 시도** | 인식 단계에서 실패했으면 처음부터 다시 듣는다. 곡은 알아냈고 검색만 실패했으면 다시 듣지 않고 검색만 다시 한다 |
| **[SRC-013-I]** | **인식 기록** | **남기지 않는다.** 들은 소리와 인식 결과를 저장하지 않으며, 사용자가 저장한 기록만 아카이브에 남는다 |
| **[SRC-013-J]** | **상시 인식** | 백그라운드에서 계속 듣는 기능은 두지 않는다 |

---

## 3. 사용자 인터랙션 및 시스템 동작
| 상태 | 제목 | 본문 | 버튼 |
| :--- | :--- | :--- | :--- |
| 듣기 전(취소한 뒤) | `음악을 듣고 곡을 찾아요` | `주변에서 나오는 음악을 들려주세요.` | [듣기 시작] |
| 듣는 중 | `듣고 있어요` | `음악이 나오는 쪽으로 기기를 가까이 대 주세요.` | [취소] |
| 검색 중 | `찾은 곡을 검색하고 있어요` | `{제목} · {아티스트}` | [취소] |
| 후보 | `기록할 곡을 골라 주세요` | `{제목} · {아티스트}`, 곡 목록 | [다시 듣기] |
| 못 찾음(15초 지남 포함) | `곡을 찾지 못했어요` | `음악이 나오는 쪽으로 더 가까이 대고 다시 시도해 주세요.` | [다시 시도] |
| 마이크 권한 거부 | `마이크를 쓸 수 없어요` | `설정에서 마이크 접근을 허용하면 음악을 듣고 곡을 찾을 수 있어요.` | [설정 열기], [다시 시도] |
| 네트워크 실패(인식·검색) | `곡 정보를 불러오지 못했어요` | `인터넷 연결을 확인하고 다시 시도해 주세요.` | [다시 시도] |
| 곡은 알아냈지만 검색 0건 | `검색 결과가 없습니다.` | `{제목} · {아티스트}` | [다시 듣기] |

- 화면 제목은 `음악 인식`이다.
- 상태가 바뀌면 제목과 본문을 VoiceOver로 읽는다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 전화가 오는 등 사용자가 누르지 않았는데 인식기가 멈추면 실패로 보지 않고 듣기 전 상태로 돌아간다.
- **연관 정책 / 안건**:
- [OQ-SRC-005 ~ OQ-SRC-008](../open-questions.md): 진입 위치, 권한 창·백그라운드에서의 15초, 인식 기록, 검색 0건
- [ARC-003: 같은 기록 중복 저장 방지](../ARC/ARC-003-duplicate-save-and-unlimited-quota.md)
- [ARC-010: 외부 검색](../ARC/ARC-010-search-debounce-and-query-limits.md)
- [ARC-019: 앨범-트랙 연결 아카이빙](../ARC/ARC-019-album-track-archive-and-anchor.md)
- [ADR-0025](../../adr/ADR-0025-spotify-search-via-backend-until-release.md): 인식은 ShazamKit, 검색은 배포 전까지 백엔드 경유 Spotify

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- 포트: `Shared/Core/Domain/Search/Sources/Interfaces/Services/MusicRecognizer.swift`, `MusicRecognizerError.swift`, `Entities/RecognizedTrack.swift` (#114)
- 화면 흐름(A 자동 시작, C ~ F, H, I): `Shared/Features/MusicRecognition/Sources/MusicRecognitionInteractor.swift`
- 진입 버튼(A, B): `Shared/Features/Search/Sources/SearchInteractor.swift` (`canRecognizeMusic`, `recognizeMusicTapped`), `MusicSearch/Screens/Sources/Search/SearchScreenView.swift`
- 연결(B, F, G): `Shared/App/Sources/AppEnvironment.swift` (`musicRecognizer`, 없으면 nil), `Root/MusicRecognitionComponent.swift`, `Root/RootRouter.swift` (`routeToMusicRecognition`), `Root/RootInteractor.swift`
- iOS 화면·문구: `MusicSearch/Screens/Sources/MusicRecognition/MusicRecognitionGuide.swift`, `MusicRecognitionScreenView.swift`
- (구현 예정) iOS ShazamKit 인식기 (#115). 그 전까지 `IOSAppEnvironment`가 `musicRecognizer: nil`을 넘겨 앱에는 버튼이 보이지 않는다

### 주요 값 및 원문 표현식
- `MusicRecognitionInteractor.listeningLimit = .seconds(15)`
- 15초의 근거: ShazamKit 카탈로그가 받는 소리 길이는 3초 이상 12초 이하다(2026-12-25 macOS에서 `SHSession().catalog`의 `minimumQuerySignatureDuration`·`maximumQuerySignatureDuration` 실측). 12초에 마이크 준비와 응답 시간 3초를 더했다

### 검증 방법
- `cd Shared && swift test --filter 'MusicRecognitionInteractorTests|MusicRecognitionRoutingTests|SearchInteractorTests'`
- `IOSScreensTests/MusicRecognitionGuideTests` (스킴 `IOSScreens`)
- 눈으로: `SharedFeatureMusicRecognitionExample` 앱의 상황별 메뉴(가짜 인식기, 마이크 안 씀), `SharedFeatureSearchExample` 앱의 마이크 버튼

### 비고
- `문구와 진입 위치는 #116에서 정한 기본값이다. 사용자 확인 전`

### 변경 이력
- `2026-12-25 제정: 검색 화면에서 진입, 15초 상한, 후보에서 직접 고르기, 인식 기록 남기지 않음 (#116)`
</details>
