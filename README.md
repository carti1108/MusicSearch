# MusicSearch

음악 검색, 아카이브 기능이 포함된 iOS 애플리케이션.

---

## 🧾 목차

- [📱 실행 화면](#-실행-화면)
- [✨ 주요 기능](#-주요-기능)
- [📂 아키텍처 및 폴더 구조](#-아키텍처-및-폴더-구조)
- [🛠 기술 스택](#-기술-스택)

---

## 📱 실행 화면

| Search | Archive |
| :---: | :---: |
| <img src="https://github.com/user-attachments/assets/cfa6799f-3209-4733-aa4c-da700d0bc285" width="150" alt="Search" /> | <img src="https://github.com/user-attachments/assets/c8f5657b-1c88-4276-be2e-b637e8211668" width="150" alt="Archive" /> |

---

## ✨ 주요 기능

| 구분 | 기능 |
| --- | --- |
| **곡·앨범 검색** | iTunes Search API로 곡·앨범 검색(디바운스). 결과 하트로 바로 아카이브 |
| **아카이브** | 들은 곡·앨범 기록(SwiftData). 장르·평점·청취일·태그, 스마트 폴더, Spotify 플레이리스트 내보내기 |
| **장르 지도** | 세부장르 지도에서 내 영역·미개척 영역 확인, 장르 크레이트에서 30초 미리듣기와 하트 저장 |

---

## 📂 아키텍처 및 폴더 구조

플랫폼 공용 로직은 `Shared/` SwiftPM 패키지에, iOS 화면과 플랫폼 구현은 `MusicSearch/` Tuist 모듈에 둔다(ADR-0016, ADR-0019).

```text
MusicSearch/                     # 저장소 루트
├── Shared/                      # 플랫폼 공용 SwiftPM 패키지 (RIBs, Swift Testing, macOS·Linux 빌드)
│   ├── App/                     # AppRoot: 탭·쌓인 화면·모달 라우팅, Composition Root
│   ├── Core/{Domain,Data,Infrastructure,Testing}/<영역>   # Archive(크레이트 포함), Search, GenreMap, Common
│   └── Features/<화면>/{Interface,Sources,Testing,Tests} # µFeature: Interactor·Router·Builder
├── MusicSearch/                 # iOS 앱 (Tuist)
│   ├── App/                     # 진입점(SceneDelegate), iOS 포트 조립(IOSAppEnvironment)
│   ├── Screens/                 # IOSScreens: SwiftUI 화면, IOSViewFactory, Example 앱
│   ├── Platform/                # IOSPlatform: SwiftData LocalDataSource, 30초 미리듣기, Spotify 어댑터
│   └── Core/                    # MSDesignSystem, Spotify 로그인·내보내기(MSDomain·MSInfrastructure), MSUtil
├── Scripts/                     # 모듈 경계(import) 검사
├── Back/                        # 백엔드 (Kotlin/Spring Boot)
└── Docs/                        # 정책(SSOT)·ADR·가이드
```

**앱 시작과 화면 연결**

```mermaid
graph LR
    Scene["SceneDelegate"] --> AppRoot["Shared AppRoot (RIBs)"]
    Scene --> Env["IOSAppEnvironment\n(App)"]
    Env --> Platform["저장소·오디오·Spotify 구현\n(IOSPlatform)"]
    AppRoot --> Factory["IOSViewFactory\n(IOSScreens)"]
    Env --> AppRoot
    AppRoot --> Features["Shared Features\nInteractor · Router"]
    Factory --> Views["SwiftUI 화면"]
    Views -. ViewAction / ViewState .-> Features
```

- `AppRoot`는 화면 Interactor와 Router를 Shared에서 만들고, 화면 자체는 `IOSViewFactory`가 SwiftUI로 만든다. 화면과 Interactor는 `ViewAction`·`ViewState`로만 주고받는다.
- 저장소·오디오·Spotify처럼 플랫폼에 기대는 기능은 Shared에 프로토콜(포트)로 두고 `IOSPlatform`이 구현한다.
- 기록과 크레이트는 `IOSPlatform`의 LocalDataSource(SwiftData) → Shared Data의 `RepositoryImpl`(DTO ↔ Entity, 도메인 오류) → UseCase 순으로 조립한다. SwiftData 모델과 오류는 `IOSPlatform` 밖으로 나가지 않는다.

### Micro-Feature 분할
Shared의 각 화면은 4개 타깃으로 나눈다.
- `Interface`: Dependency·Listener·ViewState·ViewAction 계약
- `Sources`: Interactor·Router·Builder
- `Testing`: 테스트 대역(Fake 화면·리스너·의존성)
- `Tests`: Swift Testing 단위 테스트

iOS 쪽 `Screens/Examples`에는 화면마다 독립 실행되는 Example 앱이 있다.

---

## 🛠 기술 스택

| Category | Stack |
| --- | --- |
| **Language** | Swift 6 (strict concurrency) |
| **Architecture** | RIBs(carti-RIBs-Swift), Micro-Feature, Clean Architecture |
| **Build System** | SwiftPM(Shared), Tuist(iOS) |
| **Local DB** | SwiftData |
| **UI** | SwiftUI, UIKit(내비게이션·시트) |
| **Networking** | URLSession 기반 NetworkLayer |
| **Testing** | Swift Testing, Example 앱 |
| **Open API** | iTunes Search API, Spotify Web API(로그인·플레이리스트) |
| **External Libraries** | carti-RIBs-Swift, NetworkLayer, Kingfisher |

빌드·테스트: `cd Shared && swift test`, iOS는 `tuist generate` 뒤 `IOSScreens`·`IOSPlatform`·`MusicSearch` 스킴 테스트.

모듈 경계: `Scripts/check-architecture.sh`가 폴더마다 import할 수 있는 모듈을 검사한다(`Shared/`·`MusicSearch/`가 바뀐 PR은 CI에서도 돈다). iOS 매니페스트에 빠진 의존성은 `tuist inspect dependencies --only implicit`로 찾는다.
