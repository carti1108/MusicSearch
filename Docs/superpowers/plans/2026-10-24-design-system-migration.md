# 디자인 시스템 화면 이전 (Migration) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 기능 화면 곳곳에 흩어진 UI(셀·버튼·칩·검색창·배경·리터럴 색/폰트)를 `MSDesignSystem` 컴포넌트와 토큰으로 옮기고, 마지막에 옛 `DesignSystem.swift` API를 제거한다.

**Architecture:** UIKit 화면은 그대로 두고 셀은 `UIHostingConfiguration { DS… }`로, 셀이 아닌 위치는 자식 `UIHostingController`로 컴포넌트를 끼운다. SwiftUI 화면(Archive·Settings)은 뷰를 직접 교체한다. 도메인 모델 → 컴포넌트 입력 변환은 기능 모듈 안의 작은 `<Feature>DesignMapping` 순수 함수로 두고 기능 Tests 타깃에서 검증한다. 동작(RIBs 라우팅·TCA 상태·제스처)은 바꾸지 않는다.

**Tech Stack:** Swift 6, UIKit, SwiftUI, Tuist, Swift Testing, MicroRIBs, TCA.

**Spec:** `Docs/superpowers/specs/2026-10-23-design-system-design.md` (§3 실패 기준, §4 이전 순서·내비게이션 바, §8). 컴포넌트 API는 `MSDesignSystem/Sources/Components` (PR #18), 명세는 `Docs/design-system/components/*.md`.

## Global Constraints

- 전제: PR #18(컴포넌트)이 main에 머지됨. **모든 작업은 맥에서** 한다.
- 화면 구조(UIKit/SwiftUI), RIBs·TCA 동작, 제스처(ARC-016 롱프레스·더블탭·스와이프 포함)는 바꾸지 않는다. 바뀌는 건 보이는 부분뿐이다.
- 정책을 따른다: CHT-012(순위 행: 썸네일 48, 순위 최소 폭 28, 등락 32, 접근성 크기 2줄), COM-009(미리듣기 미지원 토스트 2.5초). 이전 중 정책과 다른 값을 발견하면 멈추고 사용자에게 확인한다.
- 이전한 파일에는 리터럴 색(`UIColor(red:`, `Color(red:`, `.systemGreen` 등 시스템 색), 리터럴 폰트(`systemFont(ofSize:`, `.system(size:`), 리터럴 모서리를 남기지 않는다. 레이아웃 간격은 `DSSpacing`을 쓴다.
- 내비게이션 바: 화면별 `UINavigationBarAppearance` 설정을 지우고 시스템 기본(iOS 26+ Liquid Glass)에 맡긴다.
- PR은 기능 하나당 하나 (설계 §4). Task N의 브랜치 `refactor/ds-migration-<기능>`는 Task N−1 브랜치에서 만들고, PR base도 Task N−1 브랜치로 둔다 (스택 PR). PR 본문에 이전 전후 시뮬레이터 스크린샷을 붙인다.
- 테스트: 기능별 `tuist test <스킴>` (예: `tuist test Chart`), 각 Task 끝에 `tuist build MusicSearch`.
- **진행 방식 (2026-10-24 변경)**: 코드는 Windows에서 쓰고 빌드·테스트는 맥에서 한다. 작업을 3회차로 묶는다 — 1회차 Task 1~2, 2회차 Task 3~5, 3회차 Task 6~9. 회차가 끝나면 push하고, 사용자가 맥에서 확인한 결과(오류 포함)를 받아 고친 뒤 다음 회차로 간다. 브랜치는 `refactor/ds-migration` 하나에 Task별 커밋, PR은 마지막에 하나(기능별 전후 스크린샷을 본문에 정리). 아래 Task들의 스택 브랜치·PR 단계는 이 규칙으로 대체한다. Windows에는 Swift 컴파일러가 없으므로 테스트와 구현을 함께 쓰고, 실패 확인(RED) 단계는 생략한다.
- **확인 범위**: 기능별 테스트 스킴(`tuist test Chart` 등)과 기능 Example 앱(`FeatureChartExample` 등)으로 확인한다. 전체 앱 빌드(`tuist build MusicSearch`)는 앱 타깃을 건드리는 Task 1과 마지막 Task 9에서만 한다.
- **빌드·테스트·시뮬레이터 실행은 사용자가 직접 한다.** 에이전트는 `tuist build`/`test`/`run`, `xcodebuild`, `swift build`/`test`를 실행하지 않는다. 모든 "Run:" 단계에서 명령과 Expected를 사용자에게 제시하고 멈춘 뒤, 사용자가 알려 준 결과로 다음 단계를 판단한다 (실패 확인·시뮬레이터 확인 포함).
- 커밋 `<type>: <설명>` + `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **날씨 상태 매핑 누락**: `.unknown`·`.atmosphere`·`.drizzle`도 배경이 나와야 한다 (현재 앱과 같은 색) → Task 5 `mapsEveryCondition`.
2. **장르 여러 개**: 보관함 행은 지금처럼 첫 장르 + `+N`을 보여야 한다 → Task 6 `multipleGenresShowCount`.
3. **등락 0**: 순위 변동이 없으면 `–`/"변동 없음" → Task 2 `zeroTrendIsFlat`.
4. **셀 재사용**: `UIHostingConfiguration`은 dequeue마다 새로 설정해야 이전 행의 상태가 남지 않는다 → 각 Task 시뮬레이터 확인 단계에서 빠른 스크롤로 확인.
5. **옛 API 제거 시 남은 사용처**: 하나라도 남으면 빌드가 깨진다 → Task 9 `grep` 단계가 0건이어야 제거.

---

### Task 1: 공통 (탭 바 토큰, 로딩, 오류 문구)

**Files:**
- Modify: `MusicSearch/App/Sources/Root/RootViewController.swift` — 선택색 `UIColor(red: 0.49, green: 0.87, blue: 0.96, alpha: 1.0)` → `DSColor.tabBarSelected.uiColor`, 일반색 `white 0.6` → `DSColor.tabBarNormal.uiColor`. 앱 타깃에 `MSDesignSystem` 의존이 없으면 추가
- Modify: `MusicSearch/Core/Util/LoadingPresentable.swift` — `UIActivityIndicatorView` 대신 자식 `UIHostingController(rootView: DSLoadingIndicator(kind:))` (기존 `.medium`→`.inline`, `.large`→`.fullscreen`). `MSUtil`이 `MSDesignSystem`에 의존하게 된다(`Core/Project.swift`)
- Modify: `MusicSearch/Core/Util/ErrorPresentable.swift` — 하드코딩 문구를 `enum ErrorAlertCopy { static let title = "오류"; static let confirm = "확인"; static let cancel = "취소"; static let retry = "재시도" }`로 모음 (시스템 Alert 유지)
- Test: `MusicSearch/Core/Infrastructure/...`가 아니라 앱 빌드·실행으로 확인 (순수 로직 없음)

- [ ] **Step 1: 세 파일 수정** — `LoadingPresentable`의 공개 시그니처는 그대로 둔다
- [ ] **Step 2: 빌드** — Run: `tuist generate && tuist build MusicSearch` / Expected: 성공
- [ ] **Step 3: 시뮬레이터 확인** — 탭 선택색이 #7DDEF5, 로딩이 뜨는 화면(차트 첫 진입)에서 DS 로딩 표시, VoiceOver로 "불러오는 중"
- [ ] **Step 4: 커밋·PR** — 브랜치 `refactor/ds-migration-common` (main에서), `git commit -m "refactor: 탭 바·로딩·오류 문구를 디자인 시스템으로 이전"`, PR base `main`

---

### Task 2: 차트 (포디움, 순위 행, 세그먼트, 배경)

**Files:**
- Create: `Features/Chart/Feature/Sources/Views/ChartDesignMapping.swift`
- Modify: `ChartViewController.swift`, `Views/Cells/PodiumCell.swift`, `Views/Cells/RankListCell.swift`
- Test: `Features/Chart/Feature/Tests/Sources/ChartDesignMappingTests.swift`

**Interfaces:**
- Consumes: `DSPodiumCard(place:name:artwork:trend:)`, `DSPodiumPlace` (`layoutScale`, `verticalOffset`), `DSTrackRow(title:subtitle:artwork:size: .compact, rank:trend:showsMore: false)`, `DSTrend(delta:)`, `UISegmentedControl.applyDSStyle()`, `DSBlurredBackdrop(.artwork(_))`, `DSArtworkSource.remote(_)`
- Produces: `enum ChartDesignMapping { static func trend(for item: ChartItem) -> DSTrend; static func podiumPlace(for item: ChartItem) -> DSPodiumPlace?; static func artwork(for item: ChartItem) -> DSArtworkSource }` — `trend`는 `DSTrend(delta: item.trend)`, `podiumPlace`는 rank 1·2·3만, 나머지 nil

- [ ] **Step 1: 실패하는 테스트 작성** (`ChartItem` 픽스처는 기존 Testing 타깃/테스트의 생성 방식을 따름)

```swift
@Suite struct ChartDesignMappingTests {
    @Test func risingTrend() { #expect(ChartDesignMapping.trend(for: .fixture(rank: 4, trend: 3)) == .up(3)) }
    @Test func fallingTrend() { #expect(ChartDesignMapping.trend(for: .fixture(rank: 5, trend: -2)) == .down(2)) }
    @Test func zeroTrendIsFlat() { #expect(ChartDesignMapping.trend(for: .fixture(rank: 6, trend: 0)) == .flat) }
    @Test func podiumOnlyTopThree() {
        #expect(ChartDesignMapping.podiumPlace(for: .fixture(rank: 1, trend: 0)) == .first)
        #expect(ChartDesignMapping.podiumPlace(for: .fixture(rank: 4, trend: 0)) == nil)
    }
}
```
- [ ] **Step 2: 실패 확인** — Run: `tuist test Chart` / Expected: 컴파일 실패 (`ChartDesignMapping` 없음)
- [ ] **Step 3: `ChartDesignMapping` 구현 후 셀 교체**
  - `PodiumCell`: `contentConfiguration = UIHostingConfiguration { DSPodiumCard(...) }.margins(.all, 0)`, 컨테이너 변환은 `place.layoutScale`·`place.verticalOffset`로 (기존 1.05/−14, 0.85/18과 같음). 중복 `rankColor(_:)`·등락 라벨 코드 삭제
  - `RankListCell`: `UIHostingConfiguration { DSTrackRow(..., size: .compact, rank: item.rank, trend: ChartDesignMapping.trend(for: item), showsMore: false) }` — 기존 레이블·제약 삭제
  - `ChartViewController`: `UISegmentedControl` 수동 스타일 → `applyDSStyle()`, Kingfisher 흐림 배경 → 자식 `UIHostingController(rootView: DSBlurredBackdrop(.artwork(1위 아트)))`를 맨 뒤에, 1위가 바뀌면 rootView 갱신. `UINavigationBarAppearance` 설정 삭제
- [ ] **Step 4: 통과 확인** — Run: `tuist test Chart && tuist build MusicSearch` / Expected: PASS, 빌드 성공
- [ ] **Step 5: 시뮬레이터 확인** — 초기 화면 포디움 가운데, 스크롤 시 4위부터 행, 빠른 스크롤에서 아트·순위 섞임 없음, 접근성 글자 크기에서 순위 숫자 잘림 없음. 전후 스크린샷 저장
- [ ] **Step 6: 커밋·PR** — 브랜치 `refactor/ds-migration-chart` (Task 1 브랜치에서), `git commit -m "refactor: 차트 화면을 디자인 시스템으로 이전"`

---

### Task 3: 트랙 검색 (검색창, 결과 행, 빈 화면)

**Files:**
- Create: `Features/TrackSearch/Feature/Sources/Views/TrackSearchDesignMapping.swift`, `Views/TrackSearchHeaderView.swift`
- Modify: `TrackSearchViewController.swift`, `Views/TrackListCell.swift`
- Test: `Features/TrackSearch/Feature/Tests/Sources/TrackSearchDesignMappingTests.swift`

**Interfaces:**
- Consumes: `DSSearchField(text:placeholder:onSubmit:)`, `DSIconButton(.close, kind: .glass, accessibilityLabel:action:)`, `DSTrackRow(..., size: .regular, state:)`, `DSEmptyState(title:message:)`
- Produces:
  - `enum TrackSearchDesignMapping { static func state(isPreviewing: Bool, isArchived: Bool) -> DSTrackPlaybackState }` — 재생 중이 우선: `isPreviewing` → `.playing`, 아니고 `isArchived` → `.saved`, 그 외 `.default`. (미리듣기·보관 정보가 아직 셀에 없으면 둘 다 false로 넘김 — #4·#5 이슈에서 연결)
  - `struct TrackSearchHeaderView: View { init(text: Binding<String>, onSubmit: @escaping () -> Void, onClose: @escaping () -> Void) }` — `DSSearchField` + 닫기 `DSIconButton`, `Discover` 제목은 `DSTypography.displayLg`
  - 상단은 `@Observable final class TrackSearchHeaderModel { var text: String }`로 UIKit과 연결해, 기존 `UISearchBarDelegate`에서 호출하던 리스너 메서드를 `text` 변경·`onSubmit`·`onClose`에서 그대로 호출한다. `UISearchController`는 제거
- 빈 결과: 기존 `UILabel` → 자식 호스팅 `DSEmptyState(title: "검색 결과가 없습니다", message: "다른 키워드로 검색해 보세요")`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct TrackSearchDesignMappingTests {
    @Test func playingWinsOverSaved() { #expect(TrackSearchDesignMapping.state(isPreviewing: true, isArchived: true) == .playing) }
    @Test func savedWhenNotPlaying() { #expect(TrackSearchDesignMapping.state(isPreviewing: false, isArchived: true) == .saved) }
    @Test func defaultOtherwise() { #expect(TrackSearchDesignMapping.state(isPreviewing: false, isArchived: false) == .default) }
}
```
- [ ] **Step 2: 실패 확인** — Run: `tuist test TrackSearch` / Expected: 컴파일 실패
- [ ] **Step 3: 구현** — 기존 검색 입력 검증(SRC-001)·디바운스·페이지네이션은 인터랙터 쪽 그대로. `TrackListCell` → `UIHostingConfiguration { DSTrackRow(...) }`. 내비게이션 바 외형 설정 삭제
- [ ] **Step 4: 통과 확인** — Run: `tuist test TrackSearch && tuist build MusicSearch` / Expected: PASS
- [ ] **Step 5: 시뮬레이터 확인** — 입력·제출·지우기·닫기 동작이 이전과 같음, 빈 결과 안내, 무한 스크롤 중 행 섞임 없음. 전후 스크린샷
- [ ] **Step 6: 커밋·PR** — 브랜치 `refactor/ds-migration-track-search`, `git commit -m "refactor: 트랙 검색 화면을 디자인 시스템으로 이전"`

---

### Task 4: 음악 디깅 (시드 카드, 커버플로우, 배경)

**Files:**
- Modify: `MusicDiggingViewController.swift`, `Views/SeedTrackView.swift`, `Views/TrackCarouselCell.swift`

**Interfaces:**
- Consumes: `DSTrackCard(title:subtitle:artwork:layout: .overlay, size:state:)`, `DSCoverFlow.transform(itemMidX:centerX:containerWidth:)` → `DSCoverFlowItemTransform(transform3D, alpha, zIndex)`, `DSBlurredBackdrop(.artwork(시드 아트))`, `DSIconButton(.back, ...)`

- [ ] **Step 1: 교체**
  - `SeedTrackView` → 자식 호스팅 `DSTrackCard(layout: .overlay, size: .large)`
  - `TrackCarouselCell` → `UIHostingConfiguration { DSTrackCard(layout: .overlay, size: .medium) }`
  - `visibleItemsInvalidationHandler`의 직접 계산(`m34`, `CATransform3DRotate`, scale, alpha, zIndex) → `DSCoverFlow.transform` 결과 대입. `interGroupSpacing −10`·`.groupPagingCentered`는 유지
  - 흐림 배경 → `DSBlurredBackdrop(.artwork(시드 아트))`, 뒤로 버튼 → `DSIconButton(.back, kind: .glass, accessibilityLabel: "뒤로")`, 내비게이션 바 외형 설정 삭제
- [ ] **Step 2: 기존 테스트·빌드** — Run: `tuist test MusicDigging && tuist build MusicSearch` / Expected: PASS (`DSCoverFlow` 수식은 `DSCoverFlowTests`가 이미 고정)
- [ ] **Step 3: 시뮬레이터 확인** — 캐러셀 회전·축소·투명도가 이전과 같음(전후 영상 비교), 시드 변경 시 배경 갱신. 전후 스크린샷
- [ ] **Step 4: 커밋·PR** — 브랜치 `refactor/ds-migration-digging`, `git commit -m "refactor: 음악 디깅 화면을 디자인 시스템으로 이전"`

---

### Task 5: 날씨 추천 (배경 그라데이션, 히어로, 캐러셀)

**Files:**
- Create: `Features/WeatherRecommendation/Feature/Sources/Views/WeatherDesignMapping.swift`
- Modify: `WeatherRecommendationViewController.swift`, `Views/TrackCardCell.swift`
- Test: `Features/WeatherRecommendation/Feature/Tests/Sources/WeatherDesignMappingTests.swift`

**Interfaces:**
- Consumes: `DSWeatherBackdrop`, `DSBlurredBackdrop(.weather(_))`, `DSTrackCard(layout: .caption, size: .large)`, `DSCoverFlow`, `DSSectionHeader`, 토큰 `DSTypography.displayXl`(온도), `titleMd`(상태), `bodySm`(지역)
- Produces: `enum WeatherDesignMapping { static func backdrop(for condition: WeatherCondition) -> DSWeatherBackdrop }` — clear→clear, clouds·atmosphere→clouds, rain·drizzle→rain, thunderstorm→thunderstorm, snow·unknown→snow (현재 `gradientColors(for:)`와 같은 색)

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct WeatherDesignMappingTests {
    @Test(arguments: [
        (WeatherCondition.clear, DSWeatherBackdrop.clear), (.clouds, .clouds), (.atmosphere, .clouds),
        (.rain, .rain), (.drizzle, .rain), (.thunderstorm, .thunderstorm), (.snow, .snow), (.unknown, .snow),
    ])
    func mapsEveryCondition(_ condition: WeatherCondition, _ expected: DSWeatherBackdrop) {
        #expect(WeatherDesignMapping.backdrop(for: condition) == expected)
    }
}
```
- [ ] **Step 2: 실패 확인** — Run: `tuist test WeatherRecommendation` / Expected: 컴파일 실패
- [ ] **Step 3: 구현** — `gradientColors(for:)`와 `backgroundGradientLayer` 삭제, 배경은 자식 호스팅 `DSBlurredBackdrop(.weather(WeatherDesignMapping.backdrop(for:)))` (상태 변경 시 rootView 갱신, 기존 전환 애니메이션은 SwiftUI `.animation`으로). 히어로 리터럴 폰트(62/22/17/14pt) → 토큰. `TrackCardCell` → `UIHostingConfiguration { DSTrackCard(layout: .caption, size: .large) }`. 커버플로우 계산 → `DSCoverFlow.transform` (`interGroupSpacing −40` 유지). 섹션 제목 → `DSSectionHeader`. `UIRefreshControl`·위치 권한 흐름은 그대로. 내비게이션 바 외형 설정 삭제
- [ ] **Step 4: 통과 확인** — Run: `tuist test WeatherRecommendation && tuist build MusicSearch` / Expected: PASS
- [ ] **Step 5: 시뮬레이터 확인** — 날씨 상태별 배경(디버그로 상태 바꿔 5종), 당겨서 새로고침, 캐러셀. 전후 스크린샷
- [ ] **Step 6: 커밋·PR** — 브랜치 `refactor/ds-migration-weather`, `git commit -m "refactor: 날씨 추천 화면을 디자인 시스템으로 이전"`

---

### Task 6: 보관함 메인·폴더 상세 (행, 헤더, 플로팅 버튼, 배경)

**Files:**
- Create: `Features/Archive/Shared/Presentation/.../ArchiveDesignMapping.swift` (`ArchiveSharedPresentation` 타깃 안 — 메인·상세·검색이 함께 씀)
- Modify: `ArchiveMain/Sources/TCA/Views/ArchiveView.swift`, `ArchiveHeaderView.swift`, `TrackRowItemView.swift`(삭제 후 대체), `ArchiveFolderDetail/Sources/TCA/Views/DetailTrackRowItemView.swift`(삭제 후 대체), `ArchiveFolderDetailView.swift`
- Test: Archive 공용 테스트 타깃(`ArchiveSharedTesting`을 쓰는 Tests)에 `ArchiveDesignMappingTests.swift`

**Interfaces:**
- Consumes: `DSTrackRow(..., meta:state: .saved?, showsMore: false)`, `DSTrackRowMeta(genre:rating:)`, `DSIconButton(.search/.folder, kind: .glass, ...)`, `DSIconButton(.plus, kind: .floating, accessibilityLabel: "기록 추가")`, `DSChip(kind: .filter(isSelected:))`, `DSSectionHeader(_, action: .icon(.filter, accessibilityLabel: "필터", action:))`, `DSBlurredBackdrop(.dark)`, `DSArtworkSource.data(_)`
- Produces: `public enum ArchiveDesignMapping { public static func meta(for track: ArchivedTrack) -> DSTrackRowMeta; public static func artwork(for track: ArchivedTrack) -> DSArtworkSource }`
  - 장르 라벨: 장르 0개 → `"기타"`, 1개 → 그 장르, 2개 이상 → `"\(첫 장르) +\(개수 − 1)"`. 평점은 `track.rating` 그대로
  - 아트: 로컬 커버 데이터가 있으면 `.data`, 없고 URL이 있으면 `.remote`

- [ ] **Step 1: 실패하는 테스트 작성** (`ArchivedTrack` 픽스처는 `ArchiveSharedTesting`의 생성 방식을 따름)

```swift
@Suite struct ArchiveDesignMappingTests {
    @Test func singleGenre() { #expect(ArchiveDesignMapping.meta(for: .fixture(genres: ["R&B"], rating: 3)) == DSTrackRowMeta(genre: "R&B", rating: 3)) }
    @Test func multipleGenresShowCount() { #expect(ArchiveDesignMapping.meta(for: .fixture(genres: ["R&B", "Soul", "Pop"], rating: 4.5)).genre == "R&B +2") }
    @Test func noGenreFallsBack() { #expect(ArchiveDesignMapping.meta(for: .fixture(genres: [], rating: 3)).genre == "기타") }
}
```
- [ ] **Step 2: 실패 확인** — Run: `tuist test Archive` / Expected: 컴파일 실패
- [ ] **Step 3: 구현** — 두 행 뷰를 `DSTrackRow`로 대체(눌림 스케일 0.96/0.98 차이 제거, `DSPressStyle` 하나), `.swipeActions`(삭제)·탭 동작은 그대로. 헤더 원형 버튼 → `DSIconButton`, 필터 칩 → `DSChip`, 플로팅 + → `DSIconButton(.plus, kind: .floating)`, 흐림 원 배경 → `DSBlurredBackdrop(.dark)`. `liquidGlass`·`BouncyButtonStyle`·리터럴 폰트/색 제거
- [ ] **Step 4: 통과 확인** — Run: `tuist test Archive && tuist build MusicSearch` / Expected: PASS
- [ ] **Step 5: 시뮬레이터 확인** — 목록·스와이프 삭제·필터 시트·폴더 상세. 전후 스크린샷
- [ ] **Step 6: 커밋·PR** — 브랜치 `refactor/ds-migration-archive`, `git commit -m "refactor: 보관함 메인·폴더 상세를 디자인 시스템으로 이전"`

---

### Task 7: 보관함 검색·곡 검색·폴더·기록 추가 (검색창, 칩, 빈 화면)

**Files:**
- Modify: `ArchiveSearch/Sources/TCA/Views/ArchiveSearchView.swift`, `ArchiveTrackSearch/Sources/TCA/Views/ArchiveTrackSearchView.swift`, `ArchiveFolder/Sources/TCA/Views/ArchiveFolderView.swift`, `AddArchive/Sources/TCA/Views/AddArchiveView.swift`

**Interfaces:**
- Consumes: Task 6 `ArchiveDesignMapping`, `DSSearchField`, `DSTrackRow`, `DSArtwork`, `DSChip(kind: .input, onRemove:)`, `DSEmptyState`, `DSButton(kind: .primary/.secondary)`

- [ ] **Step 1: 교체**
  - 검색 화면 두 곳의 커스텀 필드(44pt/r10, padding 10/r10) → `DSSearchField(text: $store.query...)`, 인라인 행(48~56pt 아트, r6, `outline` 보조색) → `DSTrackRow`, `AsyncImage` → `DSArtwork`
  - 빈 결과 텍스트 → `DSEmptyState(title: "검색 결과가 없습니다")`, 폴더 없음 → `DSEmptyState(title: "폴더가 없습니다")`
  - 기록 추가: 태그 칩(10/6, X) → `DSChip(kind: .input, onRemove:)`, 시트 상단 캡슐 버튼 → `DSButton("저장", kind: .primary)`·`DSButton("취소", kind: .secondary)`. `Form`·토글·슬라이더는 시스템 그대로
  - `ArchiveFolderView`의 `Picker(.segmented)`는 시스템 그대로 둔다 (SegmentedControl 명세: SwiftUI Picker는 시스템 기본)
- [ ] **Step 2: 테스트·빌드** — Run: `tuist test Archive && tuist build MusicSearch` / Expected: PASS
- [ ] **Step 3: 시뮬레이터 확인** — 검색·곡 검색 자동 입력·태그 추가/삭제·저장 흐름이 이전과 같음. 전후 스크린샷
- [ ] **Step 4: 커밋·PR** — 브랜치 `refactor/ds-migration-archive-subscreens`, `git commit -m "refactor: 보관함 검색·폴더·기록 추가를 디자인 시스템으로 이전"`

---

### Task 8: 설정

**Files:**
- Modify: `Features/Settings/Sources/SettingsView.swift`

**Interfaces:**
- Consumes: `DSButton(_:kind: .destructive)`, `DSArtwork(_, size: .compact)`, 토큰 `DSColor.brandSpotify`

- [ ] **Step 1: 교체** — `Color(red: 29/255, green: 185/255, blue: 84/255)` 3곳 → `DSColor.brandSpotify.color`, 연결 해제 버튼 → `DSButton("연결 해제", kind: .destructive)`, 프로필 `AsyncImage` → `DSArtwork(.remote(url), size: .compact)`, 리터럴 모서리 8 → `DSRadius.sm`. 화면 단독 `.preferredColorScheme(.dark)`는 앱이 다크 전용이므로 삭제
- [ ] **Step 2: 테스트·빌드** — Run: `tuist test Settings && tuist build MusicSearch` / Expected: PASS
- [ ] **Step 3: 시뮬레이터 확인** — Spotify 연결/해제 흐름 동일. 전후 스크린샷
- [ ] **Step 4: 커밋·PR** — 브랜치 `refactor/ds-migration-settings`, `git commit -m "refactor: 설정 화면을 디자인 시스템으로 이전"`

---

### Task 9: 옛 디자인 시스템 API 제거와 마무리

**Files:**
- Modify: `MusicSearch/Core/DesignSystem/Sources/DesignSystem.swift` (삭제 또는 비움), `Docs/superpowers/specs/2026-10-23-design-system-design.md` (§8에 이전 완료 기록), `Docs/design-system/README.md`

- [ ] **Step 1: 남은 사용처 확인**

Run: `grep -rnE "CustomColor|CustomSpacing|CustomRadius|CustomTextStyle|customText\(|liquidGlass|BouncyButtonStyle" MusicSearch --include=*.swift | grep -v "Core/DesignSystem/Sources/DesignSystem.swift"`
Expected: 출력 없음. 남아 있으면 해당 화면을 먼저 이전하고 다시 확인

- [ ] **Step 2: 기능 코드 리터럴 확인**

Run: `grep -rnE "UIColor\(red:|Color\(red:|systemFont\(ofSize:|\.system\(size:|\.systemGreen|\.systemRed|\.systemYellow|\.systemOrange|UINavigationBarAppearance" MusicSearch/Features MusicSearch/App --include=*.swift | grep -v /Example/`
Expected: 출력 없음 (Example 앱은 대상 아님). 의도적으로 남긴 줄이 있으면 PR에 이유를 적는다

- [ ] **Step 3: `DesignSystem.swift` 삭제** — `Color(hex:)` 등 다른 곳에서 쓰지 않는 것도 함께
- [ ] **Step 4: 전체 확인** — Run: `tuist generate && tuist test && tuist build MusicSearch && (cd Tools/design-tokens && npm test && npm run check)` / Expected: 모두 성공
- [ ] **Step 5: 문서** — 설계 문서 §8에 "2026-xx-xx 화면 이전 완료" 항목과 실패 기준(§3) 점검 결과, README 상태 갱신
- [ ] **Step 6: 커밋·PR** — 브랜치 `refactor/ds-migration-cleanup`, `git commit -m "refactor: 옛 디자인 시스템 API 제거"`
