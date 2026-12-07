# 2026-12-07 · iOS 셸과 SwiftUI 화면, 진입점 교체 (#43-b)

> 요약: 새 프로젝트 `MusicSearch/Screens`(`IOSScreens`)에 Shared 화면 계약의 iOS 구현을 만들었다. 탭·내비게이션·모달은 UIKit 셸(`RootViewController`)이 맡고 각 화면은 디자인 시스템 컴포넌트로 다시 그린 SwiftUI 뷰다. 앱 진입점(`SceneDelegate`)은 Shared `AppRoot`를 iOS 화면 팩토리와 iOS 포트로 시작하도록 바꿨다.

## 사용 도구
- Claude Code (Claude Opus 5.5)

## 요청
- 43-b 계획 승인("추천안대로 승인"): UIKit 셸 + SwiftUI 화면, 새 Tuist 프로젝트 `MusicSearch/Screens`, 옛 Archive 뷰를 가져오지 않고 디자인 시스템으로 다시 작성, 칩·폴더의 장르는 ID 그대로(표시 이름은 후속), 설정 ⚙는 숨기고 후속 이슈 등록.
- 모달 테스트 실패 뒤 "표시 동작 분리" 선택.

## AI 산출물
- `IOSScreens` (Swift 6 언어 모드)
  - `Hosting/`: `ScreenModel`(상태·액션 전달), `HostedScreen`·`SlotHostedScreen`(SwiftUI 화면을 `StateViewContract`·`SlotViewContract`로 감쌈, 사용자가 모달을 내려 닫으면 Shared에 알림), `ModalPresenting`(모달 표시·닫기 경계)
  - `Root/RootViewController`: 아카이브·지도 탭, 아카이브 내비게이션 푸시·팝, 모달
  - 화면: 아카이브, 폴더, 폴더 상세(내보내기 진행·취소·알럿), 기록(곡·앨범, 장르, 평점, 곡 전개, 기준점, 하이라이트, 청취일, 메모), 검색, 지도·크레이트 자리의 "준비 중" 화면
  - `IOSViewFactory`: Shared `AppViewFactory` 구현
- `IOSPlatform/Composition/IOSAppEnvironment`: iOS 포트로 Shared `AppEnvironment`를 채움
- 앱: `SceneDelegate`가 `AppRoot(viewFactory: IOSViewFactory(), environment:)`를 시작. 저장소를 못 열면 메모리 저장소로, 그것도 못 열면 기록만 남기고 시작하지 않음. `BFF_BASE_URL`이 잘못되면 로컬 주소. Spotify 로그인 콜백 전달은 유지
- Tuist: `Tuist/Package.swift`에 carti-RIBs-Swift(RIBsUIKit), `Workspace.swift`에 `MusicSearch/Screens`
- 정책 근거 코드: ARC-004·005·006·007·009·013·014·019, CHANGELOG
- 후속 이슈 #59 (설정 자리와 설정 화면)

## 사람의 판단
- 결정 4건과 설정 처리는 AI 추천안을 그대로 승인.
- 모달 테스트가 두 번 연속 실패한 뒤 세 가지 방법 중 "표시 동작 분리"를 골랐다.

## 검증
- `xcodebuild test -scheme IOSScreens` 24건, `IOSPlatform` 31건 통과(iPhone 17 Pro 시뮬레이터, 헤드리스). `AppRoot` 조립 테스트는 창에 아카이브·지도 탭을 붙이고 아카이브를 고르는지 확인한다.
- 앱 스킴 `MusicSearch` 빌드 성공. Shared `swift test` 통과. 기존 iOS 모듈 스킴 테스트 12개(Feature 9, MSDesignSystem·MSDomain·MSInfrastructure) 175건 모두 통과.
- 아키텍처 린트: `Screens`·`Platform` 위반 0건. 앱 소스는 기존 `AppComponent`의 `fatalError` 1건만 남음(#46에서 삭제).

## 검증하지 못한 것
- 시뮬레이터에서 실제 화면과 기존 기기 저장소의 V1 → V2 이전. 사용자가 확인한다.
- `MusicSearch-Workspace` 스킴(`tuist test`)은 Shared 패키지 테스트 타깃이 `SharedSearchTesting`을 찾지 못해 빌드되지 않는다. 43-a부터 있던 설정 문제이고 이번 변경과 무관해 고치지 않았다. Shared는 `swift test`, iOS 쪽은 스킴별로 돌렸다.
- 장르 표시 이름, 아카이브 ⌕ 버튼(ARC-010), 빈 지도 → 기록, 앨범 카드 칩 → 지도(ARC-019), 미리 듣기, 내장 장르 맵(#44).

## AI의 판단과 정정
- 모달을 띄운 뒤 닫는 테스트가 실제 UIKit 표시 애니메이션 때문에 계속 실패했다. `animated` 주입(푸시 테스트만 해결)과 폴링 대기 두 번이 실패해 멈추고 보고했고, 사용자 선택에 따라 `ModalPresenting` 경계를 두고 테스트에서는 기록용 대역을 넣었다.
- `WindowViewHost`가 `UIKitViewControllable`을 요구해 `RootViewController`도 채택하게 했다.
- 린트가 새 `SceneDelegate`의 `fatalError`를 막아, 메모리 저장소까지 실패하면 `fault` 기록 후 시작하지 않도록 바꿨다.

## 근거 링크
- 이슈 #43, #59, ARC-004·005·006·007·009·013·014·019, ADR-0016, 브랜치 `feat/ios-shell`
