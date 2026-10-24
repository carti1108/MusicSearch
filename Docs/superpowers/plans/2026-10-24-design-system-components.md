# 디자인 시스템 컴포넌트 (SwiftUI 16종 + 카탈로그 앱) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 확정된 Figma와 컴포넌트 명세를 기준으로 `MSDesignSystem`에 SwiftUI 컴포넌트 16종과 커버플로우·세그먼트 보조 API를 구현하고, 모든 변형을 보여 주는 카탈로그 Example 앱을 만든다.

**Architecture:** 컴포넌트는 `MSDesignSystem/Sources/Components/<이름>/` 아래 SwiftUI 뷰로, 도메인 모델 없이 원시 값(문자열, URL, 숫자)만 받는다. 뷰에서 판단이 필요한 부분(스타일 매핑, 접근성 문구, 상태 전이)은 같은 폴더의 작은 순수 타입·정적 함수로 빼서 Swift Testing으로 검증하고, 보이는 결과는 카탈로그 앱과 Figma 대조로 확인한다. 카드 표면은 `dsSurface` 한 곳에서만 정의하고, 이미지 로딩은 `DSImageLoading` 프로토콜로 추상화해 앱 조립 지점에서 Kingfisher 구현을 주입한다.

**Tech Stack:** Swift 6 (strict concurrency complete), SwiftUI, UIKit(`UIHostingConfiguration`, `UISegmentedControl`, `CATransform3D`), Tuist, Swift Testing, Kingfisher(앱 타깃에서만).

**Spec:** `Docs/superpowers/specs/2026-10-23-design-system-design.md` (특히 §4, §8). 컴포넌트별 기준은 `Docs/design-system/components/<이름>.md`, 확정 Figma 구조는 `Tools/figma-builder/code.js`.

**전제:** 기반 계획(`2026-10-23-design-system-foundation.md`, PR #17)이 머지되었거나 이 브랜치가 그 위에 있다. 생성 토큰 `DSColor`·`DSSpacing`·`DSRadius`·`DSSize`·`DSEffect`·`DSTypography`, 타입 `DSColorToken`(`.color`, `.uiColor`), `DSTypographyToken`(`.uiFont(compatibleWith:)`), 모디파이어 `.dsTypography(_:)`가 있다. **모든 작업은 맥에서** 한다.

## Global Constraints

- iOS 18.0, Swift 6, `SWIFT_STRICT_CONCURRENCY = complete`, Tuist, Swift Testing(`@Suite`, `@Test`, `#expect`).
- 컴포넌트는 `MSDomain`·기능 모듈에 의존하지 않는다. `MSDesignSystem`의 외부 의존성은 0개로 유지한다(Kingfisher는 앱 타깃에만).
- 공개 타입은 기능 모듈 이름 충돌을 막기 위해 `DS` 접두어를 붙인다 (`DSTrackRow`, `DSTrend` 등). 명세 문서의 이름(`TrackRow`)은 접두어 없는 개념 이름이다.
- 색·글꼴·간격·모서리·크기는 생성 토큰만 쓴다. Figma에서 고정한 레이아웃 수치(예: TrendIndicator 폭 32, 포디움 카드 폭)는 이름 있는 `static let` 상수로 둔다. 컴포넌트 코드에 리터럴 색(`Color(red:`)·`.system(size:`·`systemFont(ofSize:`)를 쓰지 않는다.
- 콘텐츠 카드 표면은 `dsSurface(_:cornerRadius:)`로만 그린다. Apple `glassEffect`는 쓰지 않는다(시스템 크롬 전용).
- 제스처(탭·롱프레스·더블탭·스와이프)는 컴포넌트에 넣지 않는다. 버튼 액션만 예외.
- 접근성: 최소 터치 영역 `DSSize.touchTarget`(44), VoiceOver 문구는 아래 각 Task의 고정 문자열, Dynamic Type 접근성 크기에서 레이아웃 유지.
- 기존 `DesignSystem.swift`(`CustomColor`, `BouncyButtonStyle`, `.liquidGlass`)는 지우지 않는다. 제거는 이전(migration) 계획에서 한다.
- 문서·주석·접근성 문구는 한국어. 커밋은 `<type>: <설명>` 형식이고 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- 테스트 실행: 좁은 범위 `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/<Suite>`, Task 끝에 `tuist test MSDesignSystemTests`.

## Review Focus

1. **셀 재사용 중 이미지 뒤섞임**: `UIHostingConfiguration` 셀이 재사용되어 URL이 A→B로 바뀌고 A 응답이 늦게 오면, B의 이미지가 남아야 한다 → Task 2 `ignoresStaleResult`.
2. **토스트 연속 표시**: 첫 토스트의 타이머가 끝나기 전에 두 번째 토스트가 뜨면, 첫 타이머가 두 번째를 닫으면 안 된다 → Task 6 `doesNotDismissNewerToast`.
3. **큰 글자 크기**: 접근성 Dynamic Type에서 트랙 제목은 2줄까지, 기본 크기에서는 1줄 → Task 7 `titleLineLimit`.
4. **이미지 없음·실패**: URL이 `nil`이거나 로딩이 실패하면 빈칸이 아니라 플레이스홀더 → Task 2 `nilURLShowsPlaceholder`, `failureShowsPlaceholder`.
5. **커버플로우 경계값**: 컨테이너 폭이 0(레이아웃 직전)이어도 NaN 변환이 나오지 않고 항등 변환 → Task 9 `zeroWidthIsIdentity`.

---

### Task 1: 아이콘과 카드 표면 (DSIcon, dsSurface, DSGlassContainer)

**Files:**
- Create: `MusicSearch/Core/DesignSystem/Sources/Components/Icon/DSIcon.swift`
- Create: `MusicSearch/Core/DesignSystem/Sources/Components/Surface/DSSurface.swift`
- Test: `MusicSearch/Core/DesignSystem/Tests/Components/DSIconTests.swift`, `Tests/Components/DSSurfaceTests.swift`

**Interfaces:**
- Produces:
  - `public enum DSIcon: String, CaseIterable, Sendable` — raw value가 SF Symbol 이름. `public var image: Image`, `public var uiImage: UIImage?`.
    케이스와 심볼: `search "magnifyingglass"`, `folder "folder.fill"`, `back "chevron.left"`, `close "xmark"`, `plus "plus"`, `filter "line.3.horizontal.decrease.circle"`, `flame "flame.fill"`, `mic "music.mic"`, `home "house.fill"`, `chart "chart.bar.fill"`, `gear "gearshape.fill"`, `star "star.fill"`, `bookmark "bookmark.fill"`, `more "ellipsis"`, `note "music.note"`, `cloudRain "cloud.rain.fill"`, `check "checkmark"`, `info "info.circle.fill"`, `warning "exclamationmark.circle.fill"`
  - `public enum DSSurfaceStrength: Sendable { case weak, medium }`
  - `public struct DSSurfaceStyle: Equatable, Sendable { public let fill, stroke, shadow: DSColorToken; public let shadowRadius, shadowY: CGFloat; public let usesMaterial: Bool; public init(_ strength: DSSurfaceStrength) }` — `usesMaterial`는 해당 강도의 blur 토큰(`DSEffect.cardWeakBlur`/`cardMediumBlur`) > 0
  - `extension View { public func dsSurface(_ strength: DSSurfaceStrength, cornerRadius: CGFloat = DSRadius.lg) -> some View }` — `usesMaterial`이면 `.ultraThinMaterial` 위에 fill, 1pt stroke, shadow(`DSEffect.cardShadowRadius`, y `DSEffect.cardShadowY`), continuous 모서리
  - `public struct DSGlassContainer<Content: View>: View { public init(strength: DSSurfaceStrength = .weak, cornerRadius: CGFloat = DSRadius.lg, @ViewBuilder content: () -> Content) }` — 패딩 `DSSpacing.md` + `dsSurface`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSIconTests {
    @Test(arguments: DSIcon.allCases)
    func resolvesSystemSymbol(_ icon: DSIcon) { #expect(icon.uiImage != nil) }
}

@Suite struct DSSurfaceTests {
    @Test func weakUsesWeakTokensWithoutMaterial() {
        let style = DSSurfaceStyle(.weak)
        #expect(style.fill == DSColor.cardWeakFill)
        #expect(style.stroke == DSColor.cardWeakStroke)
        #expect(style.usesMaterial == false)
    }
    @Test func mediumUsesMaterial() {
        let style = DSSurfaceStyle(.medium)
        #expect(style.fill == DSColor.cardMediumFill)
        #expect(style.usesMaterial == true)
    }
    @Test func shadowComesFromTokens() {
        let style = DSSurfaceStyle(.weak)
        #expect(style.shadow == DSColor.cardShadow)
        #expect(style.shadowRadius == DSEffect.cardShadowRadius)
        #expect(style.shadowY == DSEffect.cardShadowY)
    }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist generate && tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSSurfaceTests` / Expected: 컴파일 실패 (`DSSurfaceStyle` 없음)
- [ ] **Step 3: `DSIcon.swift`, `DSSurface.swift` 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 아이콘과 카드 표면 추가"`

---

### Task 2: 앨범아트와 이미지 로딩 (DSArtwork, DSImageLoading, Kingfisher 어댑터)

**Files:**
- Create: `Sources/Components/Artwork/DSArtwork.swift`, `Sources/Components/Artwork/DSImageLoading.swift`, `Sources/Components/Artwork/ArtworkLoader.swift`
- Create: `MusicSearch/App/Sources/DesignSystem/KingfisherImageLoader.swift`
- Modify: `MusicSearch/App/Project.swift` (앱 타깃 의존성에 `.external(name: "Kingfisher")`가 없으면 추가), 앱 시작 지점(`AppDelegate`의 `didFinishLaunching` 또는 `AppComponent` 생성 직후)
- Test: `Tests/Components/ArtworkLoaderTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSIcon.note`.
- Produces:
  - `public enum DSArtworkSource: Sendable, Equatable { case remote(URL?), data(Data?) }`
  - `public enum DSArtworkSize: Sendable, Equatable { case compact, regular, large(CGFloat) }` — `public var dimension: CGFloat` (compact `DSSize.artworkCompact` 48, regular `DSSize.artworkRegular` 56, large 인자값), `public var cornerRadius: CGFloat` (compact·regular `DSRadius.sm`, large `DSRadius.lg`)
  - `public protocol DSImageLoading: Sendable { func loadImage(from url: URL, targetSize: CGSize) async throws -> UIImage }`
  - `public enum DSImageLoaders { public static func configure(_ loader: any DSImageLoading); public static var current: any DSImageLoading }` — 잠금(`OSAllocatedUnfairLock`)으로 보호. 기본값은 내부 `URLSessionImageLoader`(메모리 `NSCache`)
  - `extension EnvironmentValues { @Entry public var dsImageLoader: any DSImageLoading = DSImageLoaders.current }`
  - `@MainActor @Observable final class ArtworkLoader` — `enum Phase { case placeholder, loading, image(UIImage) }`, `private(set) var phase: Phase`, `func load(_ source: DSArtworkSource, targetSize: CGSize, using loader: any DSImageLoading) async` — 마지막으로 요청한 source의 결과만 반영한다
  - `public struct DSArtwork: View { public init(_ source: DSArtworkSource, size: DSArtworkSize) }` — 정사각 `dimension`, `cornerRadius` continuous 클립, 플레이스홀더 = `DSColor.surfaceRaised` + `DSIcon.note`(`textSecondary`), `.task(id: source)`로 로드, 접근성 숨김(`accessibilityHidden(true)`)
  - 앱: `final class KingfisherImageLoader: DSImageLoading` — `KingfisherManager.shared.retrieveImage(with:options:)`에 `DownsamplingImageProcessor(size: targetSize)`·`.scaleFactor(UIScreen.main.scale)`·`.cacheOriginalImage`. 앱 시작 시 `DSImageLoaders.configure(KingfisherImageLoader())`

- [ ] **Step 1: 실패하는 테스트 작성** (테스트 파일 안에 가짜 로더 3개: `ImmediateLoader`는 1×1 이미지를 바로 반환, `FailingLoader`는 항상 throw, `ControlledImageLoader` 액터는 URL별 `CheckedContinuation`을 쥐고 테스트가 순서를 정해 resume하며 구분용 정적 이미지 `imageA`·`imageB`를 가진다)

```swift
@MainActor @Suite struct ArtworkLoaderTests {
    @Test func nilURLShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(nil), targetSize: CGSize(width: 48, height: 48), using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }
    @Test func successShowsImage() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(URL(string: "https://a.test/1.jpg")), targetSize: CGSize(width: 48, height: 48), using: ImmediateLoader())
        #expect(loader.phase.image != nil)
    }
    @Test func failureShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.remote(URL(string: "https://a.test/1.jpg")), targetSize: CGSize(width: 48, height: 48), using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }
    @Test func invalidDataShowsPlaceholder() async {
        let loader = ArtworkLoader()
        await loader.load(.data(Data([0x00, 0x01])), targetSize: .zero, using: FailingLoader())
        #expect(loader.phase.isPlaceholder)
    }
    @Test func pngDataShowsImage() async {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).pngData { _ in }
        let loader = ArtworkLoader()
        await loader.load(.data(png), targetSize: .zero, using: FailingLoader())
        #expect(loader.phase.image != nil)
    }
    @Test func ignoresStaleResult() async {
        let a = URL(string: "https://a.test/a.jpg")!, b = URL(string: "https://a.test/b.jpg")!
        let controlled = ControlledImageLoader()
        let loader = ArtworkLoader()
        async let first: Void = loader.load(.remote(a), targetSize: .zero, using: controlled)
        async let second: Void = loader.load(.remote(b), targetSize: .zero, using: controlled)
        await controlled.resume(b, with: .imageB)
        await controlled.resume(a, with: .imageA)
        _ = await (first, second)
        #expect(loader.phase.image === ControlledImageLoader.imageB)
    }
}
```
`Phase`에 테스트용 계산 속성 `isPlaceholder`, `image`를 둔다(`ArtworkLoader.swift` 안, internal).

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/ArtworkLoaderTests` / Expected: 컴파일 실패
- [ ] **Step 3: `DSImageLoading.swift`, `ArtworkLoader.swift`, `DSArtwork.swift` 구현**
- [ ] **Step 4: 통과 확인** — 같은 명령 / Expected: PASS 6/6
- [ ] **Step 5: 앱에 Kingfisher 어댑터 연결 후 빌드** — Run: `tuist generate && tuist build MusicSearch` / Expected: 성공
- [ ] **Step 6: 커밋** — `git commit -m "feat: 디자인 시스템 앨범아트와 이미지 로더 주입 추가"`

---

### Task 3: 라벨류 (DSChip, DSRankBadge, DSTrend·DSTrendIndicator)

**Files:**
- Create: `Sources/Components/Chip/DSChip.swift`, `Sources/Components/Rank/DSRankBadge.swift`, `Sources/Components/Rank/DSTrend.swift`, `Sources/Components/Rank/DSTrendIndicator.swift`
- Test: `Tests/Components/DSChipTests.swift`, `Tests/Components/DSRankTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSIcon.close`.
- Produces:
  - `public enum DSChipKind: Sendable, Equatable { case filter(isSelected: Bool), tag, input }`
  - `public struct DSChip: View { public init(_ label: String, kind: DSChipKind, onRemove: (() -> Void)? = nil) }` — `input`이면 오른쪽에 닫기 버튼(시각 12pt, 터치 영역 44pt로 확장), filter는 버튼 특성 + 선택 상태
  - `struct DSChipStyle: Equatable { let fill, foreground: DSColorToken; let typography: DSTypographyToken; init(kind: DSChipKind) }` — filter 선택: `accentPrimary`/`textOnAccent`/`labelMd`, filter 미선택·input: `surfaceOverlay`/`textPrimary`/`labelMd`, tag: `surfaceOverlay`/`textPrimary`/`labelSm` (모서리 tag `DSRadius.xs`, 나머지 `DSRadius.full`)
  - `static func DSChip.removeAccessibilityLabel(for label: String) -> String` → `"\(label) 삭제"`
  - `public enum DSRankBadgeKind: Sendable { case list, podium }`; `public struct DSRankBadge: View { public init(rank: Int, kind: DSRankBadgeKind) }` — list 폭 28 고정
  - `struct DSRankBadgeStyle: Equatable { let typography: DSTypographyToken; let color: DSColorToken; init(rank: Int, kind: DSRankBadgeKind) }` — list: `titleMd`/`textPrimary`, podium 1위: `rankLg`/`textPrimary`, podium 2위 이하: `rankMd`/`textSecondary`
  - `static func DSRankBadge.accessibilityLabel(rank: Int) -> String` → `"\(rank)위"`
  - `public enum DSTrend: Sendable, Equatable { case up(Int), down(Int), flat; public init(delta: Int) }` — delta > 0 → `.up(delta)`, < 0 → `.down(abs)`, 0 → `.flat`. `public var symbolText: String` (`"▲ 3"`, `"▼ 2"`, `"–"`), `public var color: DSColorToken` (`trendUp`/`trendDown`/`trendFlat`), `public var accessibilityText: String` (`"3계단 상승"`, `"2계단 하락"`, `"변동 없음"`)
  - `public struct DSTrendIndicator: View { public init(_ trend: DSTrend); public static let width: CGFloat = 32 }` — `labelSm`, 가운데 정렬

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSChipTests {
    @Test func selectedFilterIsInverted() {
        #expect(DSChipStyle(kind: .filter(isSelected: true)) == DSChipStyle(fill: DSColor.accentPrimary, foreground: DSColor.textOnAccent, typography: DSTypography.labelMd))
    }
    @Test func tagIsSmall() { #expect(DSChipStyle(kind: .tag).typography == DSTypography.labelSm) }
    @Test func removeLabel() { #expect(DSChip.removeAccessibilityLabel(for: "R&B") == "R&B 삭제") }
}

@Suite struct DSRankTests {
    @Test func podiumFirstIsLargeAndPrimary() {
        let style = DSRankBadgeStyle(rank: 1, kind: .podium)
        #expect(style.typography == DSTypography.rankLg)
        #expect(style.color == DSColor.textPrimary)
    }
    @Test func podiumOthersAreMediumAndSecondary() {
        #expect(DSRankBadgeStyle(rank: 3, kind: .podium) == DSRankBadgeStyle(typography: DSTypography.rankMd, color: DSColor.textSecondary))
    }
    @Test func listUsesTitle() { #expect(DSRankBadgeStyle(rank: 4, kind: .list).typography == DSTypography.titleMd) }
    @Test func rankLabel() { #expect(DSRankBadge.accessibilityLabel(rank: 4) == "4위") }
    @Test(arguments: [(3, DSTrend.up(3)), (-2, .down(2)), (0, .flat)])
    func trendFromDelta(_ delta: Int, _ expected: DSTrend) { #expect(DSTrend(delta: delta) == expected) }
    @Test func trendTexts() {
        #expect(DSTrend.up(3).symbolText == "▲ 3")
        #expect(DSTrend.down(2).accessibilityText == "2계단 하락")
        #expect(DSTrend.flat.symbolText == "–")
        #expect(DSTrend.flat.accessibilityText == "변동 없음")
    }
}
```
(`DSChipStyle`·`DSRankBadgeStyle`은 테스트에서 쓰는 memberwise init을 internal로 둔다.)

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSRankTests` / Expected: 컴파일 실패
- [ ] **Step 3: 네 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 칩·순위·등락 컴포넌트 추가"`

---

### Task 4: 버튼과 검색창 (DSButton, DSIconButton, DSPressStyle, DSSearchField)

**Files:**
- Create: `Sources/Components/Button/DSButton.swift`, `Sources/Components/Button/DSIconButton.swift`, `Sources/Components/Button/DSButtonAppearance.swift`, `Sources/Components/SearchField/DSSearchField.swift`
- Test: `Tests/Components/DSButtonTests.swift`, `Tests/Components/DSSearchFieldTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSIcon`, `dsSurface`.
- Produces:
  - `public enum DSButtonKind: Sendable { case primary, secondary, destructive }`
  - `public struct DSButton: View { public init(_ title: String, kind: DSButtonKind = .primary, isLoading: Bool = false, action: @escaping () -> Void) }` — 캡슐, 패딩 가로 `DSSpacing.md`·세로 10, 최소 높이 44, 라벨 `titleMd`. 로딩 중에는 `ProgressView` + 액션 무시 + 접근성 값 `"불러오는 중"`
  - `public enum DSIconButtonKind: Sendable { case glass, floating }`; `public struct DSIconButton: View { public init(_ icon: DSIcon, kind: DSIconButtonKind = .glass, accessibilityLabel: String, action: @escaping () -> Void) }` — glass 44pt 원형 `dsSurface(.medium)`, floating 56pt 흰 원형 + 그림자
  - `struct DSButtonAppearance: Equatable { enum Background: Equatable { case color(DSColorToken), glass } ; let background: Background; let foreground: DSColorToken; let minSide: CGFloat; init(kind: DSButtonKind, isEnabled: Bool); init(iconKind: DSIconButtonKind) }`
    - primary: `.color(accentPrimary)`/`textOnAccent`/44 · secondary: `.glass`/`textPrimary`/44 · destructive: `.color(statusError)`/`textPrimary`/44 · 비활성(모든 텍스트 버튼): `.color(surfaceOverlay)`/`textDisabled`
    - glass 아이콘: `.glass`/`textPrimary`/44 · floating: `.color(accentPrimary)`/`textOnAccent`/56
  - `public struct DSPressStyle: ButtonStyle` — 눌림 시 0.96 스케일 (기존 `BouncyButtonStyle` 대체)
  - `static func DSButton.performsAction(isLoading: Bool) -> Bool`
  - `public struct DSSearchField: View { public init(text: Binding<String>, placeholder: String = "아티스트, 곡 제목 검색", onSubmit: @escaping () -> Void = {}) }` — 캡슐 `surfaceOverlay`, 높이 `DSSize.touchTarget`, 포커스 시 `borderDefault` 1pt, 돋보기 `DSIcon.search`, 지우기 버튼 접근성 `"검색어 지우기"`
  - `static func DSSearchField.showsClearButton(for text: String) -> Bool`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSButtonTests {
    @Test func primaryIsWhiteCapsule() {
        let a = DSButtonAppearance(kind: .primary, isEnabled: true)
        #expect(a.background == .color(DSColor.accentPrimary))
        #expect(a.foreground == DSColor.textOnAccent)
        #expect(a.minSide == DSSize.touchTarget)
    }
    @Test func secondaryIsGlass() { #expect(DSButtonAppearance(kind: .secondary, isEnabled: true).background == .glass) }
    @Test func disabledIsDimmed() {
        let a = DSButtonAppearance(kind: .destructive, isEnabled: false)
        #expect(a.background == .color(DSColor.surfaceOverlay))
        #expect(a.foreground == DSColor.textDisabled)
    }
    @Test func floatingIs56() { #expect(DSButtonAppearance(iconKind: .floating).minSide == 56) }
    @Test func loadingSuppressesAction() { #expect(DSButton.performsAction(isLoading: true) == false) }
}

@Suite struct DSSearchFieldTests {
    @Test func clearHiddenWhenEmpty() { #expect(DSSearchField.showsClearButton(for: "") == false) }
    @Test func clearShownWhenTyped() { #expect(DSSearchField.showsClearButton(for: "S") == true) }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSButtonTests` / Expected: 컴파일 실패
- [ ] **Step 3: 네 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 버튼과 검색창 추가"`

---

### Task 5: 구역 제목·빈 화면·로딩 (DSSectionHeader, DSEmptyState, DSLoadingIndicator)

**Files:**
- Create: `Sources/Components/SectionHeader/DSSectionHeader.swift`, `Sources/Components/EmptyState/DSEmptyState.swift`, `Sources/Components/Loading/DSLoadingIndicator.swift`
- Test: `Tests/Components/DSStatusViewsTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSIcon`, Task 4 `DSButton(kind: .secondary)`.
- Produces:
  - `public enum DSSectionHeaderAction { case none; case text(String, action: () -> Void); case icon(DSIcon, accessibilityLabel: String, action: () -> Void) }`
  - `public struct DSSectionHeader: View { public init(_ title: String, action: DSSectionHeaderAction = .none) }` — 제목 `headlineMd`, 헤더 특성(`.isHeader`), 텍스트 액션 `labelMd`/`textSecondary`, 아이콘 액션 22pt `textSecondary` + 44pt 터치 영역
  - `public struct DSEmptyState: View { public init(icon: DSIcon = .note, title: String, message: String? = nil, actionTitle: String? = nil, action: (() -> Void)? = nil) }` — 아이콘 숨김, 제목+설명을 한 요소로
  - `static func DSEmptyState.accessibilityText(title: String, message: String?) -> String` → 설명이 있으면 `"\(title), \(message)"`, 없으면 `title`
  - `public enum DSLoadingKind: Sendable { case inline, fullscreen }`; `public struct DSLoadingIndicator: View { public init(kind: DSLoadingKind = .inline); public static let accessibilityLabel = "불러오는 중" }` — fullscreen은 `DSColor.backgroundBase` 60% 덮개, 나타날 때 VoiceOver 공지

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSStatusViewsTests {
    @Test func emptyStateJoinsTitleAndMessage() {
        #expect(DSEmptyState.accessibilityText(title: "검색 결과가 없습니다", message: "다른 키워드로 검색해 보세요") == "검색 결과가 없습니다, 다른 키워드로 검색해 보세요")
    }
    @Test func emptyStateTitleOnly() { #expect(DSEmptyState.accessibilityText(title: "폴더가 없습니다", message: nil) == "폴더가 없습니다") }
    @Test func loadingLabel() { #expect(DSLoadingIndicator.accessibilityLabel == "불러오는 중") }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSStatusViewsTests` / Expected: 컴파일 실패
- [ ] **Step 3: 세 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 구역 제목·빈 화면·로딩 추가"`

---

### Task 6: 토스트 (DSToast, dsToast)

**Files:**
- Create: `Sources/Components/Toast/DSToast.swift`, `Sources/Components/Toast/DSToastPresentation.swift`
- Test: `Tests/Components/DSToastTests.swift`

**Interfaces:**
- Consumes: Task 1 `DSIcon.note`/`.check`/`.warning`, `dsSurface(.medium, cornerRadius: DSRadius.xl)`.
- Produces:
  - `public enum DSToastKind: Sendable { case info, success, error }` — 아이콘·색: info `note`/`textPrimary`, success `check`/`statusSuccess`, error `warning`/`statusError`
  - `public struct DSToastItem: Identifiable, Equatable, Sendable { public let id: UUID; public let message: String; public let kind: DSToastKind; public let actionTitle: String?; public init(message: String, kind: DSToastKind = .info, actionTitle: String? = nil); public var displayDuration: Duration }` — 액션 없음 2.5초, 있음 4초
  - `public struct DSToast: View { public init(_ item: DSToastItem, onAction: (() -> Void)? = nil) }` — 메시지 `bodySm` 최대 2줄, 액션 `labelMd`/`accentTint`, 나타날 때 `AccessibilityNotification.Announcement(message).post()`
  - `extension View { public func dsToast(_ item: Binding<DSToastItem?>, onAction: ((DSToastItem) -> Void)? = nil) -> some View }` — 하단(탭 바 위 16pt) 오버레이, `displayDuration` 뒤 자동 닫힘, 동작 줄이기가 켜져 있으면 전환 애니메이션 없음
  - `enum DSToastDismissal { static func shouldDismiss(current: DSToastItem?, scheduledID: UUID) -> Bool }` — 현재 항목의 id가 예약한 id와 같을 때만 true

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSToastTests {
    @Test func durationWithoutAction() { #expect(DSToastItem(message: "보관함에 담았어요").displayDuration == .seconds(2.5)) }
    @Test func durationWithAction() { #expect(DSToastItem(message: "보관함에 담았어요", kind: .success, actionTitle: "실행 취소").displayDuration == .seconds(4)) }
    @Test func dismissesScheduledToast() {
        let item = DSToastItem(message: "A")
        #expect(DSToastDismissal.shouldDismiss(current: item, scheduledID: item.id))
    }
    @Test func doesNotDismissNewerToast() {
        let first = DSToastItem(message: "A"), second = DSToastItem(message: "B")
        #expect(DSToastDismissal.shouldDismiss(current: second, scheduledID: first.id) == false)
    }
    @Test func nothingToDismiss() { #expect(DSToastDismissal.shouldDismiss(current: nil, scheduledID: UUID()) == false) }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSToastTests` / Expected: 컴파일 실패
- [ ] **Step 3: 두 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 토스트 추가"`

---

### Task 7: 트랙 행 (DSTrackRow)

**Files:**
- Create: `Sources/Components/Track/DSTrackRow.swift`, `Sources/Components/Track/DSTrackPlaybackState.swift`, `Sources/Components/Track/PlaybackEqualizer.swift`
- Test: `Tests/Components/DSTrackRowTests.swift`

**Interfaces:**
- Consumes: Task 1 `dsSurface`, `DSIcon.more`/`.bookmark`/`.star`; Task 2 `DSArtwork`, `DSArtworkSource`; Task 3 `DSRankBadge(kind: .list)`, `DSTrend`, `DSTrendIndicator`, `DSChip(kind: .tag)`.
- Produces:
  - `public enum DSTrackPlaybackState: Sendable, Equatable { case `default`, playing, saved }` — Task 8도 사용
  - `public enum DSTrackRowSize: Sendable { case compact, regular }` — 아트 `.compact`/`.regular`, 세로 패딩 `DSSpacing.xs`/`DSSpacing.sm`
  - `public struct DSTrackRowMeta: Sendable, Equatable { public let genre: String; public let rating: Double?; public init(genre: String, rating: Double?) }`
  - `public struct DSTrackRow: View { public init(title: String, subtitle: String, artwork: DSArtworkSource, size: DSTrackRowSize = .regular, state: DSTrackPlaybackState = .default, rank: Int? = nil, trend: DSTrend? = nil, meta: DSTrackRowMeta? = nil, showsMore: Bool = true) }` — 순서: 순위 · 아트 · 제목/부제 · meta(장르 칩 위, `★ 평점` 아래) · 등락 · trailing. 간격 `DSSpacing.sm`, 가로 패딩 `DSSpacing.sm`, `dsSurface(surfaceStrength, cornerRadius: DSRadius.lg)`, 행 전체를 한 접근성 요소로 묶음
  - `enum DSTrackRowTrailing: Equatable { case none, more, equalizer, bookmark; init(state: DSTrackPlaybackState, showsMore: Bool) }` — playing → equalizer, saved → bookmark, default → showsMore ? more : none
  - `static func DSTrackRow.surfaceStrength(for state: DSTrackPlaybackState) -> DSSurfaceStrength` — playing → medium, 그 외 weak
  - `static func DSTrackRow.formattedRating(_ rating: Double) -> String` — 소수 첫째 자리 (`"3.0"`)
  - `static func DSTrackRow.titleLineLimit(isAccessibilitySize: Bool) -> Int` — true → 2, false → 1 (부제도 동일)
  - `static func DSTrackRow.accessibilityText(title: String, subtitle: String, rank: Int?, trend: DSTrend?, meta: DSTrackRowMeta?, state: DSTrackPlaybackState) -> String` — 쉼표+공백으로 순서대로: `"\(rank)위"`, 제목, 부제, `"장르 \(genre)"`, `"평점 \(rating)"`, `trend.accessibilityText`, 상태(`"재생 중"`/`"보관됨"`). 없는 항목은 생략
  - `PlaybackEqualizer` (internal): 막대 3개 `accentTint`, 동작 줄이기면 정지

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSTrackRowTests {
    @Test func playingUsesMediumSurface() { #expect(DSTrackRow.surfaceStrength(for: .playing) == .medium) }
    @Test func savedUsesWeakSurface() { #expect(DSTrackRow.surfaceStrength(for: .saved) == .weak) }
    @Test(arguments: [
        (DSTrackPlaybackState.playing, true, DSTrackRowTrailing.equalizer),
        (.saved, true, .bookmark), (.default, true, .more), (.default, false, .none),
    ])
    func trailing(_ state: DSTrackPlaybackState, _ showsMore: Bool, _ expected: DSTrackRowTrailing) {
        #expect(DSTrackRowTrailing(state: state, showsMore: showsMore) == expected)
    }
    @Test func ratingHasOneDecimal() {
        #expect(DSTrackRow.formattedRating(3) == "3.0")
        #expect(DSTrackRow.formattedRating(4.5) == "4.5")
    }
    @Test func titleLineLimit() {
        #expect(DSTrackRow.titleLineLimit(isAccessibilitySize: false) == 1)
        #expect(DSTrackRow.titleLineLimit(isAccessibilitySize: true) == 2)
    }
    @Test func chartRowReadsRankFirst() {
        #expect(DSTrackRow.accessibilityText(title: "Beauty and a Beat", subtitle: "Justin Bieber", rank: 4, trend: .down(2), meta: nil, state: .default)
                == "4위, Beauty and a Beat, Justin Bieber, 2계단 하락")
    }
    @Test func archiveRowReadsMeta() {
        #expect(DSTrackRow.accessibilityText(title: "E85", subtitle: "Don Toliver", rank: nil, trend: nil, meta: DSTrackRowMeta(genre: "R&B", rating: 4.5), state: .saved)
                == "E85, Don Toliver, 장르 R&B, 평점 4.5, 보관됨")
    }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSTrackRowTests` / Expected: 컴파일 실패
- [ ] **Step 3: 세 파일 구현** — 제목 `titleMd`, 부제 `bodySm`/`textSecondary`, `@Environment(\.dynamicTypeSize).isAccessibilitySize`로 줄 수 결정
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 트랙 행 추가"`

---

### Task 8: 트랙 카드와 포디움 (DSTrackCard, DSPodiumCard)

**Files:**
- Create: `Sources/Components/Track/DSTrackCard.swift`, `Sources/Components/Podium/DSPodiumCard.swift`
- Test: `Tests/Components/DSTrackCardTests.swift`, `Tests/Components/DSPodiumCardTests.swift`

**Interfaces:**
- Consumes: Task 2 `DSArtwork`, Task 3 `DSRankBadge(kind: .podium)`, `DSTrend`, `DSTrendIndicator`, Task 7 `DSTrackPlaybackState`, `PlaybackEqualizer`, `DSTrackRow.accessibilityText`.
- Produces:
  - `public enum DSTrackCardLayout: Sendable { case overlay, caption }`; `public enum DSTrackCardSize: Sendable { case medium, large }`
  - `public struct DSTrackCard: View { public init(title: String, subtitle: String, artwork: DSArtworkSource, layout: DSTrackCardLayout, size: DSTrackCardSize = .large, state: DSTrackPlaybackState = .default) }`
    - overlay: 아트가 카드 전체, 하단 55%에 검정 0→75% 스크림, 왼쪽 아래 제목(large `headlineMd`, medium `titleMd`)·부제(`bodySm`), 오른쪽 위 상태 표시, 모서리 `DSRadius.xl`, `cardWeakStroke` 1pt, 그림자
    - caption: 아트(모서리 `DSRadius.lg`, 그림자) 아래 가운데 정렬 제목·부제, 간격 `DSSpacing.sm`
  - `static func DSTrackCard.frameSize(layout: DSTrackCardLayout, size: DSTrackCardSize) -> CGSize` — overlay medium 220×260, overlay large 300×250, caption medium 아트 140×140, caption large 아트 200×200
  - `public enum DSPodiumPlace: Int, Sendable, CaseIterable { case first = 1, second, third }` — `cardWidth` 124/104/104, `artworkSide` 96/72/72, `nameTypography` `titleMd`/`labelMd`/`labelMd`, `layoutScale` 1.05/0.85/0.85, `verticalOffset` −14/18/18 (앱 `PodiumCell` 값)
  - `public struct DSPodiumCard: View { public init(place: DSPodiumPlace, name: String, artwork: DSArtworkSource, trend: DSTrend) }` — `DSGlassContainer` 대신 `dsSurface(.weak, cornerRadius: DSRadius.xl)`, 순위 숫자는 카드 왼쪽 위 밖으로 겹침(x −8, y 1위 −18·나머지 −12), 이름 최대 2줄 가운데. 크기·오프셋 변환은 포디움을 배치하는 쪽이 `layoutScale`·`verticalOffset`로 적용
  - `static func DSPodiumCard.accessibilityText(place: DSPodiumPlace, name: String, trend: DSTrend) -> String` → `"1위, Ariana Grande, 변동 없음"`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSTrackCardTests {
    @Test func overlaySizes() {
        #expect(DSTrackCard.frameSize(layout: .overlay, size: .medium) == CGSize(width: 220, height: 260))
        #expect(DSTrackCard.frameSize(layout: .overlay, size: .large) == CGSize(width: 300, height: 250))
    }
    @Test func captionArtwork() { #expect(DSTrackCard.frameSize(layout: .caption, size: .large) == CGSize(width: 200, height: 200)) }
}

@Suite struct DSPodiumCardTests {
    @Test func firstIsLargerAndRaised() {
        #expect(DSPodiumPlace.first.cardWidth == 124)
        #expect(DSPodiumPlace.first.artworkSide == 96)
        #expect(DSPodiumPlace.first.layoutScale == 1.05)
        #expect(DSPodiumPlace.first.verticalOffset == -14)
    }
    @Test(arguments: [DSPodiumPlace.second, .third])
    func othersAreSmallerAndLowered(_ place: DSPodiumPlace) {
        #expect(place.cardWidth == 104)
        #expect(place.layoutScale == 0.85)
        #expect(place.verticalOffset == 18)
    }
    @Test func reads() { #expect(DSPodiumCard.accessibilityText(place: .first, name: "Ariana Grande", trend: .flat) == "1위, Ariana Grande, 변동 없음") }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSPodiumCardTests` / Expected: 컴파일 실패
- [ ] **Step 3: 두 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 트랙 카드와 포디움 카드 추가"`

---

### Task 9: 배경·커버플로우·세그먼트 (DSBlurredBackdrop, DSCoverFlow, UISegmentedControl 스타일)

**Files:**
- Create: `Sources/Components/Backdrop/DSBlurredBackdrop.swift`, `Sources/Components/CoverFlow/DSCoverFlow.swift`, `Sources/Components/Segmented/UISegmentedControl+DSStyle.swift`
- Test: `Tests/Components/DSBackdropTests.swift`, `Tests/Components/DSCoverFlowTests.swift`, `Tests/Components/DSSegmentedStyleTests.swift`

**Interfaces:**
- Consumes: Task 2 `DSArtwork`, `DSArtworkSource`.
- Produces:
  - `public enum DSWeatherBackdrop: Sendable, CaseIterable { case clear, clouds, rain, thunderstorm, snow }` — `public var colors: (top: DSColorToken, bottom: DSColorToken)` = `DSColor.weather<상태>Top/Bottom`. (앱의 `.unknown`은 이전 계획에서 `.snow`로 매핑 — 현재 앱과 같은 색)
  - `public enum DSBackdropSource: Sendable, Equatable { case artwork(DSArtworkSource), weather(DSWeatherBackdrop), dark }`
  - `enum DSBackdropRendering: Equatable { case blurredArtwork(DSArtworkSource), gradient(top: DSColorToken, bottom: DSColorToken), dark, solid; init(source: DSBackdropSource, reduceTransparency: Bool) }` — 투명도 줄이기면 항상 `.solid`(`backgroundBase`)
  - `public struct DSBlurredBackdrop: View { public init(_ source: DSBackdropSource); public static let artworkBlurRadius: CGFloat = 40; public static let overlayOpacity: Double = 0.35 }` — 화면 전체(`ignoresSafeArea`), 접근성 숨김. artwork는 아트를 화면보다 크게 채워 흐림 + 검정 35% 덮개, weather는 위→아래 그라데이션(덮개 없음), dark는 `backgroundBase`
  - `public struct DSCoverFlowItemTransform: Equatable { public let transform3D: CATransform3D; public let alpha: CGFloat; public let zIndex: Int }` (Equatable은 `CATransform3DEqualToTransform`)
  - `public enum DSCoverFlow { public static func transform(itemMidX: CGFloat, centerX: CGFloat, containerWidth: CGFloat) -> DSCoverFlowItemTransform }` — 앱 공식 그대로: progress = min(|itemMidX − centerX| / (containerWidth / 2), 1) (폭 ≤ 0이면 0), scale 1 − 0.25·progress, angle progress·π/4.5 (왼쪽 +, 오른쪽 −), m34 −1/500, alpha 1 − 0.5·progress, zIndex Int((1 − progress)·100). 날씨·디깅의 중복 `visibleItemsInvalidationHandler`를 이전 계획에서 이걸로 대체
  - `extension UISegmentedControl { public func applyDSStyle() }` — `selectedSegmentTintColor = DSColor.accentPrimary.uiColor`, `backgroundColor = DSColor.cardWeakFill.uiColor`, 일반 제목/아이콘 `textSecondary`, 선택 `textOnAccent`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Suite struct DSBackdropTests {
    @Test func rainGradient() {
        #expect(DSBackdropRendering(source: .weather(.rain), reduceTransparency: false) == .gradient(top: DSColor.weatherRainTop, bottom: DSColor.weatherRainBottom))
    }
    @Test func reduceTransparencyIsSolid() {
        #expect(DSBackdropRendering(source: .artwork(.remote(nil)), reduceTransparency: true) == .solid)
    }
}

@Suite struct DSCoverFlowTests {
    @Test func centerIsFrontmost() {
        let t = DSCoverFlow.transform(itemMidX: 200, centerX: 200, containerWidth: 400)
        #expect(t.alpha == 1)
        #expect(t.zIndex == 100)
        #expect(t.transform3D.m11 == 1)
    }
    @Test func edgeIsSmallestAndFaded() {
        let t = DSCoverFlow.transform(itemMidX: 0, centerX: 200, containerWidth: 400)
        #expect(t.alpha == 0.5)
        #expect(t.zIndex == 0)
    }
    @Test func sidesRotateOpposite() {
        let left = DSCoverFlow.transform(itemMidX: 100, centerX: 200, containerWidth: 400)
        let right = DSCoverFlow.transform(itemMidX: 300, centerX: 200, containerWidth: 400)
        #expect(left.transform3D.m13.sign != right.transform3D.m13.sign)
    }
    @Test func zeroWidthIsIdentity() {
        let t = DSCoverFlow.transform(itemMidX: 50, centerX: 0, containerWidth: 0)
        #expect(!t.transform3D.m11.isNaN)
        #expect(t.alpha == 1)
    }
}

@MainActor @Suite struct DSSegmentedStyleTests {
    @Test func selectedSegmentIsWhite() {
        let control = UISegmentedControl(items: ["A", "B"])
        control.applyDSStyle()
        #expect(control.selectedSegmentTintColor == DSColor.accentPrimary.uiColor)
    }
}
```

- [ ] **Step 2: 실패 확인** — Run: `tuist test MSDesignSystemTests -- -only-testing:MSDesignSystemTests/DSCoverFlowTests` / Expected: 컴파일 실패
- [ ] **Step 3: 세 파일 구현**
- [ ] **Step 4: 통과 확인** — Run: `tuist test MSDesignSystemTests` / Expected: PASS
- [ ] **Step 5: 커밋** — `git commit -m "feat: 디자인 시스템 배경·커버플로우·세그먼트 스타일 추가"`

---

### Task 10: 카탈로그 Example 앱과 마무리

**Files:**
- Modify: `MusicSearch/Core/Project.swift` — 타깃 `MSDesignSystemExample` 추가 (`product: .app`, `bundleId: "\(ProjectEnvironment.bundlePrefix).MSDesignSystemExample"`, `infoPlist: .extendingDefault(with: ["UILaunchScreen": [:]])`, `sources: ["DesignSystem/Example/Sources/**"]`, 의존 `MSDesignSystem`, `settings: ProjectEnvironment.projectSettings`) + `schemes`에 `.scheme(name: "MSDesignSystemExample", buildAction: .buildAction(targets: ["MSDesignSystemExample"]))`
- Create: `MusicSearch/Core/DesignSystem/Example/Sources/CatalogApp.swift`(`@main`, 다크 고정), `CatalogView.swift`(목록), `CatalogEntry.swift`, `Pages/<컴포넌트>Page.swift` × 16, `Pages/CoverFlowPage.swift`, `Pages/UIKitHostingPage.swift`
- Modify: `Docs/design-system/components/*.md` 16개 — 상단 줄 다음에 `> 구현: \`DSTrackRow\` (MusicSearch/Core/DesignSystem/Sources/Components/Track/DSTrackRow.swift)` 형식 한 줄, `Docs/design-system/README.md` 컴포넌트 표에 Swift 타입 열 추가

**Interfaces:**
- Consumes: Task 1~9의 공개 API 전부.
- Produces: `enum CatalogEntry: String, CaseIterable, Identifiable` — 컴포넌트 16종(명세 문서 이름과 동일) + `coverFlow` + `uikitHosting`. 각 페이지는 해당 명세의 변형·상태 표를 그대로 나열하고, 페이지 상단 툴바에 Dynamic Type 토글(기본 ↔ `.accessibility3`)을 둔다. `UIKitHostingPage`는 `UICollectionView` 리스트에 `UIHostingConfiguration { DSTrackRow(...) }` 셀 100개(원격 URL `https://picsum.photos/seed/<i>/200`)를 보여 재사용·이미지 뒤섞임을 눈으로 확인한다. `CoverFlowPage`는 `UICollectionViewCompositionalLayout`(`.groupPagingCentered`, `interGroupSpacing −40`)에 `DSCoverFlow.transform`을 적용한다.

- [ ] **Step 1: 매니페스트와 카탈로그 작성 후 빌드**

Run: `tuist generate && tuist build MSDesignSystemExample`
Expected: 성공

- [ ] **Step 2: 시뮬레이터에서 실행해 Figma와 대조** — 각 페이지 스크린샷을 Figma `Components` 페이지와 비교. 차이가 있으면 해당 컴포넌트를 고치거나, 의도한 개선이면 명세 문서의 "비고"에 적는다. 셀 100개를 빠르게 스크롤해 이미지가 다른 행에 섞이지 않는지, Dynamic Type 접근성 크기에서 잘림이 없는지 확인

- [ ] **Step 3: 컴포넌트 코드 리터럴 검사**

Run: `grep -rnE "Color\(red:|UIColor\(red:|\.system\(size:|systemFont\(ofSize:|glassEffect" MusicSearch/Core/DesignSystem/Sources/Components`
Expected: 출력 없음

- [ ] **Step 4: 문서 갱신** — 컴포넌트 문서 16개에 구현 줄, README 표에 Swift 타입 열

- [ ] **Step 5: 전체 확인**

Run: `tuist test MSDesignSystemTests && tuist build MusicSearch && (cd Tools/design-tokens && npm test && npm run check)`
Expected: 모두 성공

- [ ] **Step 6: 커밋**

```bash
git add MusicSearch/Core/Project.swift MusicSearch/Core/DesignSystem/Example Docs/design-system
git commit -m "feat: 디자인 시스템 카탈로그 Example 앱 추가"
```
