# [SET-003] 화면 모드(라이트·다크)

| 상태 | 적용 범위 | 대상 모듈 | 최종 갱신 |
| :---: | :---: | :---: | :---: |
| `확정` | 설정 화면, 앱 전체 화면 | Shared `Features/Settings`, iOS `Screens`·`Platform` | 2026-12-16 |

---

## 1. 정책 개요
사용자가 설정에서 앱의 화면 모드를 고릅니다. 기본은 아이폰 설정을 따르고, 라이트나 다크로 고정할 수 있습니다.

---

## 2. 상세 규칙 및 기준
| 항목 | 규칙 |
| :--- | :--- |
| **선택지** | `시스템 설정`(기기 설정을 따름), `라이트`, `다크` |
| **기본값** | **시스템 설정**. 저장된 값이 없거나 모르는 값이면 시스템 설정으로 본다 |
| **저장** | 선택은 **기기에만** 저장한다. 서버로 보내지 않는다 |
| **적용** | 고르는 즉시 앱 전체(시트·장르맵 포함)에 적용하고, 앱을 다시 켜도 유지한다 |
| **위치** | 설정 화면 맨 위 `화면` 칸의 `화면 모드` 분할 버튼 |

---

## 3. 사용자 인터랙션 및 시스템 동작
- 설정에서 모드를 바꾸면 화면이 바로 그 모드로 바뀝니다. 확인 창은 없습니다.
- 시스템 설정을 고르면 아이폰의 라이트·다크 전환을 그대로 따릅니다.

---

## 4. 예외 및 연관 정책
- **예외 사항**: 없음.
- **연관 정책 / 안건**:
- [SET-002: 곡을 열 음악 앱 선택](./SET-002-music-app-selection.md) — 같은 방식(기기에만 저장)

---

<details>
<summary><b>🛠️ 개발 구현 및 검증 세부사항 (클릭하여 펼치기)</b></summary>

### 구현 근거 코드
- Shared: `Shared/Core/Domain/Common/Sources/Interfaces/AppearancePreference.swift`, `Shared/Core/Domain/Archive/Sources/UseCases/FetchAppearanceModeUseCase.swift`·`SaveAppearanceModeUseCase.swift`, `Shared/Features/Settings/Sources/SettingsInteractor.swift`
- iOS: `MusicSearch/Platform/Sources/Appearance/AppearancePreferenceImpl.swift` (UserDefaults 저장, 창에 적용), `MusicSearch/Screens/Sources/Settings/SettingsScreenView.swift`

### 주요 값 및 원문 표현식
- `화면`, `화면 모드`, `시스템 설정`, `라이트`, `다크`

### 검증 방법
- `Shared SettingsInteractorTests`: 저장된 모드 표시, 고르면 저장
- `iOS SettingsDisplayTests`: 선택지 문구, `AppearancePreferenceImplTests`: 기본값·저장·모르는 값

### 비고
- 없음

### 변경 이력
- `2026-12-26 설정 화면의 읽기·저장을 UseCase로 감싸 근거 코드 갱신 (규칙 변경 없음)`
- `2026-12-16 신설 (#105)`
</details>
