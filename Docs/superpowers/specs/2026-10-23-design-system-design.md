# MusicSearch 디자인 시스템 설계

- 작성일: 2026-10-23
- 상태: 확정 (2026-10-24, Figma 확정)
- 후속 프로젝트: Android 앱 (별도 브레인스토밍 예정, 이 디자인 시스템 명세를 Compose로 구현)

## 1. 의도와 이유

MusicSearch는 같은 앱을 iOS(Swift)와 Android(Kotlin) 네이티브로 각각 만드는 개인 프로젝트다. 배포는 하지 않는다. 목적은 두 가지를 증명하는 것이다.

1. 두 언어·플랫폼을 다룰 수 있다.
2. iOS에서 지켜 온 설계 가치(추상화, 관심사 분리, 프로토콜 기반 설계, DI, 컴포지션, 테스트 용이성)가 플랫폼과 무관하게 통한다.

디자인 시스템은 Android보다 먼저 진행한다. 이 프로젝트로 추가로 어필하려는 역량은 다음 세 가지다 (사용자 발언 기준).

- 디자인 시스템 명세와 Figma 디자인을 읽고 Swift/SwiftUI로 iOS 디자인 시스템 컴포넌트를 구현하는 능력
- 기존 화면에 흩어진 UI를 디자인 시스템 컴포넌트로 옮긴 경험
- 재사용 가능한 UI 컴포넌트 설계 경험

현재 명세도 Figma도 없으므로 새로 만든다. 방향은 "새 디자인"이 아니라 **지금 앱의 생김새를 체계화하고, 개선할 수 있는 것은 개선**하는 것이다.

## 2. 현재 상태 (2026-10-23 조사)

- `MusicSearch/Core/DesignSystem/Sources/DesignSystem.swift` (모듈 `MSDesignSystem`) 단일 파일:
  - `CustomColor` 약 50개 (다크 전용 hex, Material 명명), `CustomSpacing`, `CustomRadius`, `CustomTextStyle` + `.customText(_:)`, `.liquidGlass(cornerRadius:)`, `BouncyButtonStyle`.
  - 컴포넌트 없음. 타이포그래피·글래스·버튼 스타일은 SwiftUI 전용. UIKit은 `UIColor(CustomColor.x)`로 색만 사용.
- 화면: UIKit ViewController 약 41개 (Chart, TrackSearch, MusicDigging, WeatherRecommendation), SwiftUI는 Archive·Settings (`UIHostingController`로 호스팅, TCA).
- 하드코딩: 리터럴 폰트 약 39곳, 리터럴 색 약 48곳, 리터럴 모서리 약 22곳. 최다 위반: `PodiumCell`, `RankListCell`, `TrackListCell`, `TrackCarouselCell`, `WeatherRecommendationViewController`, `SettingsView`.
- 불일치 예시:
  - 트랙 행 7가지 변형 (`TrackListCell`, `TrackCardCell`, `TrackCarouselCell`, `SeedTrackView`, `TrackRowItemView`, `DetailTrackRowItemView`, Archive 검색 화면의 인라인 행), 아트 크기 48~64pt, 모서리 6~16, 보조 텍스트 14/16pt.
  - 보조 텍스트 색이 `outline(#3A3A3C)`인 곳이 있어 `#121212` 배경 위 대비 부족.
  - 검색창 3종, 칩 패딩 3종, 내비게이션 바 외형을 5개 화면에서 각자 설정.
  - `rankColor(_:)`·등락 표시 로직이 `PodiumCell`/`RankListCell`에 중복.
  - 이미지 로딩: UIKit은 `UIImageView+RemoteImage`(Kingfisher), SwiftUI는 `AsyncImage`로 분리.
- 배포 타깃: iOS 18.0.

## 3. 목표 / 비목표 / 실패 기준

### 목표
- 플랫폼 중립 디자인 시스템 명세 (토큰 + 컴포넌트 규격)를 만든다.
- 명세를 바탕으로 Figma 초안을 만든다 (Claude가 Figma 커넥터로 작성, 사용자가 다듬음).
- iOS 컴포넌트를 SwiftUI로 구현하고, 기존 모든 화면의 흩어진 UI를 컴포넌트로 이전한다.
- 이전 과정에서 개선 가능한 디자인은 개선한다 (일관성, 대비, 터치 영역 등).

### 비목표
- UIKit 화면을 SwiftUI로 재작성하지 않는다. 화면은 UIKit 그대로, 컴포넌트만 SwiftUI로 끼워 넣는다 (사용자 결정).
- 열린 이슈의 기능(#4 미리듣기, #5 원터치 보관·커스텀 태그, #6 동기화)을 구현하지 않는다. 컴포넌트에 그 상태가 들어갈 자리만 마련한다.
- 화면 문구의 영어/한국어 혼용 정리는 범위 밖 (문구 문제이지 디자인 시스템 문제가 아님).
- 라이트 모드는 만들지 않는다. 다만 토큰을 의미 단위로 정의해 나중에 추가할 수 있게 한다.
- Android Compose 구현은 이 프로젝트가 아니다 (후속 프로젝트).

### 실패 기준 (동작해도 실패)
- 명세와 Figma와 코드가 서로 다른 값을 말한다.
- 컴포넌트가 특정 화면에 맞춰져 다른 화면에서 재사용되지 않는다 (트랙 행이 결국 다시 여러 개로 갈라짐).
- 이전 후에도 기능 모듈에 리터럴 색·폰트·모서리가 남아 있다.
- 디자인 시스템 모듈이 특정 기능 모듈이나 도메인 모델에 의존한다.

## 4. 결정된 사항

### 사용자가 결정한 것
- 기본 스타일: **글래스 카드** (현재 Archive `TrackRowItemView` 스타일을 앱 전체 기준으로 확장). 목업 비교에서 A안 선택.
- Figma 초안은 Claude가 만든다.
- 공통 컴포넌트로 묶고, 개선할 수 있는 디자인은 개선한다.
- UIKit 화면은 유지, 컴포넌트만 SwiftUI.
- 열린 이슈는 "염두에 두되 기능은 만들지 않음".
- **글래스 적용 범위**: 시스템 크롬(내비게이션 바, 탭 바, 검색바, 세그먼트 컨트롤, 툴바 버튼, 시트, 알럿)은 iOS 26+ Apple Liquid Glass를 그대로 쓰고 커스텀 스타일링하지 않는다. 콘텐츠 카드(TrackRow, TrackCard, GlassContainer 등)는 자체 글래스 카드 스타일을 쓴다 (Apple HIG: Liquid Glass는 내비게이션 계층용). iOS 18~25에서 시스템 크롬은 OS 기본 외형을 따른다.
- **카드 스타일은 바뀔 수 있다**: 사용자가 "지금은 글래스지만 나중에 바뀔 수 있다"고 함. 따라서 콘텐츠 카드의 표면 스타일(글래스 여부, 채움, 테두리, 그림자)은 한 곳(표면 토큰 + 단일 표면 컴포넌트/모디파이어)에서만 정의하고, 개별 컴포넌트가 글래스를 직접 그리지 않는다. 표면 스타일을 바꾸면 모든 카드가 함께 바뀌어야 한다.
- **디자인 SSOT는 Figma**: Figma 변수(Variables)와 컴포넌트가 기준이다. 토큰 JSON은 Figma에서 내보낸 결과물이고, Swift 코드는 JSON에서 생성한다 (Figma → JSON → Swift). 사용자가 Figma를 다듬고 확정한 뒤에 iOS 컴포넌트 구현을 시작한다. "명세와 Figma를 읽고 구현한다"는 어필 포인트를 실제 흐름으로 재현하기 위함.

### 컴포넌트 목록 (Claude 제안, 사용자 이의 없음)

| 컴포넌트 | 대체 대상 | 필수 변형·상태 |
|---|---|---|
| TrackRow | 트랙 행 7종 | 크기(compact/regular), 상태(default/playing #4/saved #5), trailing 슬롯, 보조 정보 슬롯(장르 칩·평점) |
| TrackCard | `TrackCardCell`, `TrackCarouselCell`, `SeedTrackView` | 크기(medium/large) |
| Artwork | Kingfisher/AsyncImage/로컬 이미지 혼용 | 원격 URL·로컬 데이터, 플레이스홀더, 크기·모서리 토큰 |
| Chip | 장르 칩 3종, 필터 칩 | filter(선택 가능), tag, input(삭제 가능, #5) |
| SearchField | 검색창 3종 | 기본/포커스/입력 지우기 |
| Button | `BouncyButtonStyle`, 원형 아이콘 버튼, FAB, Settings 버튼 | primary/secondary/destructive/icon/floating, disabled, loading |
| SegmentedControl | `UISegmentedControl`, `Picker(.segmented)` | 텍스트/아이콘 |
| SectionHeader | UILabel·`Section(header:)` 혼용 | 제목, 선택적 액션 |
| EmptyState | 텍스트·UILabel 혼용 | 아이콘·제목·설명·선택적 액션 |
| LoadingIndicator | `UIActivityIndicatorView`, `ProgressView` | 인라인/전체 화면 |
| Toast | 없음 (신규, #5 보관 피드백·넛지용) | 정보/성공/오류, 선택적 액션 |
| RankBadge·TrendIndicator | `PodiumCell`/`RankListCell` 중복 로직 | 순위 1~3 강조, 상승/하락/유지 |
| GlassContainer | `.liquidGlass`, `UIVisualEffectView` 혼용 | 모서리·강도 토큰 |
| BlurredBackdrop | 화면별 흐림 원·흐림 이미지 배경 | 이미지 기반/그라데이션 기반 |
| NavigationBar 외형 | 5개 화면 개별 설정 | 공통 외형 하나 |

오류 알림은 시스템 Alert를 유지하되 문구 상수만 정리한다 (Claude 판단).

### Claude가 정한 것 (사용자 검토 대상)
- **진행 순서**: (1) Claude가 토큰·컴포넌트 명세 초안과 Figma 초안을 함께 만든다 → (2) 사용자가 Figma에서 다듬고 확정한다 → (3) Figma 변수를 토큰 JSON으로 내보낸다 → (4) JSON에서 Swift 생성 → (5) 컴포넌트 구현 → (6) 기능별 이전. 확정 후 Figma가 바뀌면 (3)부터 다시 흘린다.
- **명세 위치**: `Docs/design-system/`. 토큰은 `Docs/design-system/tokens/*.json` (W3C Design Tokens 형식, Figma에서 내보낸 결과물 — 손으로 고치지 않음), 컴포넌트 명세는 컴포넌트당 마크다운 1개(목적, 해부도, 변형·상태, 토큰 사용, 접근성, 해당 Figma 컴포넌트 링크, iOS/Android 매핑 메모).
- **Figma → JSON 내보내기 방법**: 빌더 재량 (Figma 기본 변수 내보내기, Tokens Studio 플러그인 등). 단, 같은 입력이면 같은 JSON이 나오는 반복 가능한 방법이어야 하고, 방법을 `Docs/design-system/README.md`에 적는다. Figma REST Variables API는 Enterprise 요금제 전용이므로 전제하지 않는다.
- **Figma 커넥터**: 쓰기 가능 여부(프레임·컴포넌트·변수 생성)는 계획 첫 단계에서 로그인 후 확인한다. 쓰기가 불가능하면 Claude가 명세·토큰 JSON 초안을 만들고 사용자가 Figma에 옮기는 방식으로 바꾼다. 이 경우에도 확정 후 기준은 Figma다.
- **토큰 → 코드 생성**: Style Dictionary로 JSON에서 Swift 코드를 생성한다 (후속 Android에서 Kotlin도 같은 JSON에서 생성). 생성된 Swift 파일은 저장소에 커밋해, iOS 빌드에 Node가 필요 없게 한다. "하나의 명세를 두 플랫폼이 구현"을 코드로 보여주기 위함.
- **불일치 방지**: JSON에서 다시 생성한 Swift가 커밋된 파일과 다르면 실패하는 검사(스크립트)를 둔다.
- **제스처는 컴포넌트 밖**: 컴포넌트는 시각 상태(playing, saved 등)만 가진다. 탭·롱프레스·더블탭·스와이프 처리는 기능 모듈의 셀/화면이 맡는다. UIKit 목록의 행 선택·스와이프 액션과 충돌하지 않게 하기 위함 (ARC-016, COM-009 기능 구현 시 셀 쪽에서 붙임).
- **토큰 정리**: 현재 색 50개 중 실제 사용되는 것 위주로 의미 토큰(예: `text.primary`, `text.secondary`, `surface.glass`)을 정의하고 원시 팔레트와 분리한다. 대비는 WCAG AA(본문 4.5:1) 충족.
- **UIKit 연결**: 목록 셀은 `UIHostingConfiguration`으로 SwiftUI 컴포넌트를 넣는다. 셀이 아닌 위치는 `UIHostingController` 자식 VC로 넣는다. 타이포그래피·색 토큰은 UIKit에서도 쓸 수 있게 `UIFont`/`UIColor` 접근자를 함께 생성한다.
- **모듈 구조**: 기존 Tuist 5계층 원칙을 따른다. `MSDesignSystem`(구현), `MSDesignSystemExample`(컴포넌트 카탈로그 앱), `MSDesignSystemTests`. 디자인 시스템은 도메인 모델(`Track` 등)에 의존하지 않고 원시 값(제목, 아티스트, 이미지 소스)만 받는다.
- **이미지 로딩**: Artwork 컴포넌트는 이미지 로딩을 프로토콜로 추상화하고, Kingfisher 구현은 주입한다 (디자인 시스템이 Kingfisher에 직접 의존할지 여부는 빌더 재량이나, 테스트에서 교체 가능해야 함).
- **글래스 무게 문제**: 긴 목록에서 글래스가 무거워 보일 수 있어, 표면 강도를 토큰(약/중: 채움 불투명도·테두리 불투명도·블러 여부)으로 두고 목록 행은 약하게 적용한다.
- **내비게이션 바 외형**: 5개 화면의 개별 `UINavigationBarAppearance` 설정을 제거하고 시스템 기본(Liquid Glass)에 맡긴다. 필요한 경우 제목 색 정도만 공통으로 둔다.
- **접근성**: Dynamic Type 대응(최소 xxxLarge까지 레이아웃 유지), VoiceOver 라벨, 최소 터치 영역 44pt.
- **이전 순서**: 기반 토큰 → 컴포넌트 → 기능별 이전(기능 하나당 PR 하나). 각 이전 PR에 이전 전후 스크린샷을 첨부해 "흩어진 UI를 옮긴 경험"의 증거로 남긴다.
- **Figma 구성**: 토큰 페이지(색·타이포·간격·모서리·글래스), 컴포넌트 페이지(변형·상태별 컴포넌트), 대표 화면 3~4개(차트, 트랙 검색, 보관함, 디깅)를 컴포넌트로 조립한 화면. Figma 변수(Variables)는 토큰 JSON과 이름을 맞춘다.

## 5. 제약
- iOS 빌드·테스트는 맥에서만 가능. 명세·토큰·Figma 작업은 어느 기기에서든 가능.
- iOS 배포 타깃 18.0, Swift 6, Tuist, 테스트는 Swift Testing.
- 서비스 정책 SSOT는 `Docs/policies/`. 컴포넌트 동작이 정책(예: ARC-016 보관 제스처, COM-009 미리듣기)과 관련되면 정책을 따르고, 충돌하면 사용자에게 확인한다.
- 기존 동작(TCA 상태, RIBs 라우팅)은 바꾸지 않는다. 이전은 보이는 부분만 바꾼다.

## 6. 빌더 재량
- 각 토큰의 구체 값, 타이포 스케일 단계 수, 컴포넌트 API 세부 시그니처.
- Figma 프레임 배치와 페이지 이름.
- 컴포넌트 테스트 방식(로직 단위 테스트 범위, 스냅샷 테스트 도입 여부).
- 기능별 이전 순서.
- ADR 기록 여부(토큰 코드 생성 도입, Figma SSOT 채택은 ADR 후보).

## 7. 범위 밖으로 발견된 문제
- 정책 ARC-016은 `확정` 상태이고 "구현 근거 코드"로 5개 파일(예: `Core/DesignSystem/Sources/BookmarkFeedbackOverlay.swift`)을 적고 있으나 모두 존재하지 않는다. 이슈 #5가 열려 있어 정책 상태 표기가 잘못된 것으로 보인다. 이 프로젝트에서 고치지 않으며, 사용자가 별도로 처리 여부를 정한다.

## 8. 변경 이력

### 2026-10-24 — Figma 초안을 실제 앱 기준으로 재구성
- **이유**: 첫 Figma 초안은 앱 화면을 보지 않고 코드 조사만으로 조립해 실제 앱과 많이 달랐다 (사용자 지적). README 스크린샷과 앱 코드 값을 기준으로 다시 만들었다.
- **방법**: Figma MCP Starter 한도(월 20회) 때문에 Figma 개발 플러그인(`Tools/figma-builder`)을 만들어 사용자가 데스크톱 앱에서 실행한다. 사용자는 Figma를 직접 다루지 않으므로, 확정 단계(계획 Task 7)는 "사용자가 Figma를 보고 말로 피드백 → Claude가 플러그인에 반영"으로 바뀐다.
- **토큰 추가** (앱 코드의 리터럴을 토큰화, 필수 토큰으로 지정): `color.accent.tint`(#7DDEF5, 탭 선택색), `color.tabBar.selected/normal`, `color.weather.{clear,clouds,rain,thunderstorm,snow}.{top,bottom}`, 타이포 `display.xl`(62), `rank.lg`(54 Black), `rank.md`(42 Black).
- **컴포넌트 변경**: PodiumCard 추가(PodiumCell 대체) → 16종. TrackRow는 `surface` 축을 없애고(playing이면 medium) Boolean 속성 `rank`/`meta`/`trend`/`trailing`로 차트·보관함·검색 행을 하나로 표현. TrackCard는 `layout=overlay|caption` 추가, 캐러셀은 커버플로우(회전은 레이아웃 담당). Button `secondary`·`icon`은 글래스. RankBadge는 `kind=list|podium-first|podium-other`(흰색·회색 숫자). BlurredBackdrop은 `source=image|weather|dark`이고 image는 대표 곡 아트(차트 1위, 디깅 시드).
- **시스템 참고**: 떠 있는 탭 바(`System / TabBar`)는 시스템 크롬이라 구현 대상이 아니며 앱 스타일만 기록한다.
- **rank 색 토큰 삭제**: `color.rank.*`(노랑·회색·주황)와 그것만 쓰던 primitive `yellow.500`·`orange.500`은 실제 앱에서 쓰이지 않아 삭제한다 (사용자 결정). Figma 변수는 플러그인이 지운다.
- **열린 항목**: 설정(Settings)·기록 추가 시트는 스크린샷이 없어 Screens에 없다.

### 2026-10-25 — 기능 화면 이전 완료
- **범위**: 공통(탭 바·로딩·오류), 차트, 트랙 검색, 음악 디깅, 날씨 추천, 보관함(메인·폴더 상세·검색·곡 검색·폴더·기록 추가), 설정. 옛 `DesignSystem.swift`(`CustomColor`·`CustomSpacing`·`CustomRadius`·`customText`·`liquidGlass`·`BouncyButtonStyle`) 삭제. 계획: [`2026-10-24-design-system-migration.md`](../plans/2026-10-24-design-system-migration.md)
- **실패 기준(§3) 점검**
  - 명세·Figma·코드 값: 카드 크기는 TrackCard 명세(overlay 220×260·300×250), 검색 행은 TrackRow regular로 맞추고 정책 SRC-011을 함께 고쳤다. Figma와의 값 대조는 이번 작업에서 따로 하지 않았다.
  - 재사용: 트랙 행은 `DSTrackRow` 하나로 차트·트랙 검색·보관함·곡 검색이 쓰고, 보관함은 공용 `ArchiveTrackRowView`로 메인·폴더 상세·검색이 같은 행을 쓴다. 카드는 `DSTrackCard` 하나로 디깅(overlay)·날씨(caption)가 쓴다.
  - 리터럴: 기능 모듈·앱에서 리터럴 색·폰트·`UINavigationBarAppearance` 검색 결과 0건 (Example 앱 제외).
  - 의존성: `MSDesignSystem`은 시스템 프레임워크만 import하고 기능·도메인 모듈에 의존하지 않는다.
- **계획과 달리 정한 것**: 검색 빈 화면 문구는 SRC-009 그대로, 날씨 `unknown` 배경은 WTR-008대로 기본 배경, 디깅 뒤로 버튼·기록 추가 저장/취소는 시스템 내비게이션 바 버튼 유지, 설정 문구는 SET-001("연동 해제"). `DSTrackCard.frameSize`를 공개했다.
- **알려진 차이**: 보관함 필터 아이콘의 '적용 중' 색 표시는 `DSSectionHeader`에 상태가 없어 사라졌다(VoiceOver 라벨로 대신 알림). 필요하면 SectionHeader에 활성 상태를 추가한다.

### 2026-10-25 — 시스템 크롬은 플랫폼 기본 ([ADR-0009](../../adr/ADR-0009-system-chrome-platform-native.md))
- **이유**: 검색만 직접 만든 컴포넌트(`DSSearchField`)라 시스템과 모양이 다르고, 시스템이 해 주던 취소·키보드·높이를 직접 구현하다 버그가 생겼다. Android와 공유할 범위의 기준도 필요했다.
- **결정**: 시스템 크롬(내비게이션 바·탭 바·검색바·세그먼트·시트·툴바·알럿)은 플랫폼 기본을 쓰고 색 토큰만 입힌다. 플랫폼 간에는 콘텐츠 컴포넌트와 토큰만 같게 맞춘다.
- **반영**: 트랙 검색은 `UISearchController`, 보관함 검색·곡 검색은 `.searchable`로 되돌렸다. 앱 탭 바의 모서리·반투명 배경·그림자 덮어쓰기를 지우고 선택·기본 색 토큰만 남겼다. `SearchField` 명세는 '시스템 크롬 참고'로 분류를 바꾸고 `DSSearchField`는 카탈로그용으로 남긴다. Figma Screens의 검색창·탭 바는 참고용이다.
