# 디자인 시스템 기반 (명세 · Figma · 토큰 파이프라인) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 플랫폼 중립 토큰·컴포넌트 명세와 Figma 초안을 만들고, Figma → 토큰 JSON → Swift 코드로 이어지는 반복 가능한 파이프라인을 구축한다.

**Architecture:** 토큰은 W3C Design Tokens(DTCG) JSON 하나(`Docs/design-system/tokens/tokens.json`)에 `primitive`/`semantic` 두 그룹으로 둔다. `Tools/design-tokens/`(Node + Style Dictionary 4)가 JSON을 검증하고 `semantic` 토큰만 Swift로 생성하며, 생성물과 커밋된 파일의 불일치를 검사한다. Swift 쪽은 손으로 쓴 토큰 타입(`DSColorToken`, `DSTypographyToken`) 위에 생성 코드가 얹힌다. Figma 변수는 JSON과 같은 이름 체계를 쓰고, 확정 후에는 Figma에서 내보낸 결과가 JSON을 덮어쓴다.

**Tech Stack:** Node 24 / npm 11, style-dictionary 4.x(정확한 버전은 package-lock에 고정), node:test, Swift 6, SwiftUI/UIKit, Tuist, Swift Testing, Figma(커넥터 또는 수동).

**Spec:** `Docs/superpowers/specs/2026-10-23-design-system-design.md`

**이 계획의 범위:** 스펙의 진행 순서 (1)~(4)와 Figma 확정 게이트까지. 컴포넌트 구현(5)과 기능별 이전(6)은 Figma 확정 후 확정된 값·컴포넌트 구조를 근거로 별도 계획 2개(`design-system-components`, `design-system-migration`)로 작성한다. 지금 쓰면 Figma에서 바뀔 값을 추측해 적게 되기 때문이다.

## Global Constraints

- iOS 배포 타깃 18.0, Swift 6 (Sendable 준수), Tuist, 테스트는 Swift Testing(`@Suite`, `@Test`, `#expect`).
- iOS 빌드·테스트(Task 3)는 맥에서만 한다. Node 작업과 문서·Figma 작업은 Windows에서 가능하다.
- 디자인 SSOT는 Figma다. Task 6 이후 `tokens.json`은 손으로 고치지 않는다 (그 전까지는 초안 원본).
- `MSDesignSystem`은 기능 모듈·도메인 모델(`MSDomain` 등)에 의존하지 않는다.
- 다크 모드만. 라이트 모드 없음. 토큰은 의미 단위(`semantic`)로 정의.
- 기능 코드가 쓰는 공개 API는 `semantic` 토큰뿐이다. `primitive`는 Swift로 생성하지 않는다.
- 본문 텍스트 대비는 WCAG AA 4.5:1 이상. 최소 터치 영역 44pt.
- 기존 `DesignSystem.swift`(`CustomColor` 등)는 이 계획에서 지우지 않는다. 제거는 이전(migration) 계획에서 한다.
- 문서는 한국어. 커밋은 `<type>: <설명>` 형식이고 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- 이름 대응 규칙(전 Task 공통): Figma 변수 `color/text/primary` (컬렉션 `semantic`) ↔ JSON `semantic.color.text.primary` ↔ Swift `DSColor.textPrimary`.

## Review Focus

1. **CRLF 체크아웃**: Windows에서 `core.autocrlf`로 생성 파일이 CRLF가 되어도 `npm run check`가 거짓 불일치를 내지 않아야 한다 → Task 2 테스트 `check ignores line-ending differences`.
2. **변경 없는 Figma 재내보내기**: 키 순서·부동소수 잡음(0.0700000003)이 있어도 import 결과가 바이트 단위로 같아야 한다 → Task 6 테스트 `round trip is byte-identical`, `normalizes float noise`.
3. **큰 글자 크기(Dynamic Type)**: 접근성 최대 크기에서 폰트가 커지고 줄 간격 계산이 음수가 되지 않아야 한다 → Task 3 테스트 `scales up at accessibility sizes`, `line spacing is never negative`.
4. **Figma에서 변수 이름 변경/삭제**: import가 조용히 넘어가지 않고 빠진 필수 토큰 이름을 나열하며 실패해야 한다 → Task 1 `reports missing required token`, Task 6 `import fails when a required token disappears`.
5. **참조 순환·잘못된 참조**: `{...}` 참조가 없거나 순환이면 어느 토큰인지 밝히고 실패해야 한다 → Task 1 `reports unresolved reference`, `reports circular reference`.

---

### Task 1: 토큰 초안 JSON과 검증기

**Files:**
- Create: `Tools/design-tokens/package.json`, `Tools/design-tokens/.gitignore` (`node_modules/`)
- Create: `Tools/design-tokens/src/contrast.js`, `src/required-tokens.js`, `src/validate.js`, `validate-cli.js`
- Create: `Docs/design-system/tokens/tokens.json`
- Test: `Tools/design-tokens/test/contrast.test.js`, `test/validate.test.js`

**Interfaces:**
- Produces:
  - `contrastRatio(hexA: string, hexB: string) -> number` (WCAG 2.x 상대 휘도 공식, 6자리 hex만 허용)
  - `REQUIRED_TOKENS: string[]` (아래 표의 `semantic.*` 전체 경로)
  - `CONTRAST_PAIRS: Array<{ fg: string, bg: string, min: number }>`
  - `validateTokens(tokens: object) -> string[]` (오류 메시지 배열, 빈 배열이면 통과)
  - npm 스크립트: `test` (`node --test`), `validate` (`node validate-cli.js ../../Docs/design-system/tokens/tokens.json`, 오류 시 exit 1)

**토큰 초안 (스펙 §2 현재 값 + 개선).** 모든 숫자 토큰은 `"$type": "number"`(단위 없는 pt). 색은 `"$type": "color"`, 6자리 또는 8자리 hex. 참조는 `{primitive.color.gray.100}` 형식.

| 경로 | 값 |
|---|---|
| `primitive.color.gray.{0,50,100,150,200,300,400,500,550,600,700,1000}` | `#000000 #0A0A0A #121212 #1C1C1E #2C2C2E #3A3A3C #48484A #8E8E93 #9C9CA1 #A1A1A6 #EBEBF5 #FFFFFF` |
| `primitive.color.red.{300,500,900}` | `#FF8A80 #FF453A #3A0A0A` |
| `primitive.color.green.{500,spotify}` | `#30D158 #1DB954` |
| `primitive.color.yellow.500`, `primitive.color.orange.500` | `#FFD60A`, `#FF9F0A` |
| `primitive.color.white-alpha.{a07,a12,a14,a30}` | `#FFFFFF12 #FFFFFF1F #FFFFFF24 #FFFFFF4D` |
| `primitive.color.black-alpha.a20` | `#00000033` |
| `semantic.color.background.base` | `{gray.0}` |
| `semantic.color.surface.{base,raised,overlay}` | `{gray.100} {gray.150} {gray.200}` |
| `semantic.color.text.{primary,secondary,disabled,onAccent}` | `{gray.1000} {gray.550} {gray.400} {gray.0}` (secondary는 대비 개선을 위해 `#8E8E93` → `#9C9CA1`) |
| `semantic.color.border.{subtle,default}` | `{gray.200} {gray.300}` |
| `semantic.color.accent.primary` | `{gray.1000}` |
| `semantic.color.status.{error,errorContainer,onErrorContainer,success}` | `{red.500} {red.900} {red.300} {green.500}` |
| `semantic.color.trend.{up,down,flat}` | `{green.500} {red.500} {gray.500}` |
| `semantic.color.rank.{first,second,third,other}` | `{yellow.500} {gray.600} {orange.500} {gray.300}` |
| `semantic.color.brand.spotify` | `{green.spotify}` |
| `semantic.color.card.{weak,medium}.fill` | `{white-alpha.a07} {white-alpha.a12}` |
| `semantic.color.card.{weak,medium}.stroke` | `{white-alpha.a14} {white-alpha.a30}` |
| `semantic.color.card.shadow` | `{black-alpha.a20}` |
| `semantic.space.{xxs,xs,sm,md,lg,xl,xxl}` | `4 8 12 16 24 32 48` |
| `semantic.radius.{xs,sm,md,lg,xl,xxl,full}` | `4 8 12 16 24 32 9999` |
| `semantic.size.touchTarget`, `semantic.size.artwork.{compact,regular}` | `44`, `48 56` |
| `semantic.effect.card.{weak,medium}.blur` | `0 24` |
| `semantic.effect.card.shadow.{radius,y}` | `10 4` |
| `semantic.typography.<style>.{fontFamily,fontSize,lineHeight,fontWeight,letterSpacing}` | 아래 |

(표의 `{gray.0}`은 `{primitive.color.gray.0}`의 줄임 표기. JSON에는 전체 경로로 쓴다.)

| style | fontFamily | size | lineHeight | weight | letterSpacing |
|---|---|---|---|---|---|
| `display.lg` | SF Pro | 36 | 40 | 800 | -1.44 |
| `headline.md` | SF Pro | 24 | 30 | 600 | -0.48 |
| `title.md` | SF Pro | 17 | 22 | 600 | 0 |
| `body.lg` | SF Pro | 18 | 26 | 400 | 0 |
| `body.md` | SF Pro | 16 | 24 | 400 | 0 |
| `body.sm` | SF Pro | 14 | 20 | 400 | 0 |
| `label.md` | SF Pro | 13 | 16 | 600 | 0 |
| `label.sm` | SF Pro | 12 | 16 | 600 | 0.96 |
| `mono.sm` | SF Mono | 11 | 14 | 500 | 0 |

`fontFamily`는 `"$type": "fontFamily"`, 나머지는 `number`.

**`CONTRAST_PAIRS`** (모두 `min: 4.5`): `text.primary`·`text.secondary` 각각 × `background.base`, `surface.base`, `surface.raised`, `surface.overlay` / `text.onAccent` × `accent.primary` / `status.error` × `surface.base` / `status.onErrorContainer` × `status.errorContainer`. 경로는 `semantic.color.` 접두어 포함 전체 경로.

- [ ] **Step 1: 실패하는 테스트 작성**

`test/contrast.test.js`:
```js
test('white on black is 21:1', () => assert.equal(Math.round(contrastRatio('#FFFFFF', '#000000') * 100) / 100, 21));
test('#777777 on white is 4.48:1', () => assert.equal(Math.round(contrastRatio('#777777', '#FFFFFF') * 100) / 100, 4.48));
test('order does not matter', () => assert.equal(contrastRatio('#121212', '#9C9CA1'), contrastRatio('#9C9CA1', '#121212')));
```

`test/validate.test.js` (픽스처는 실제 `tokens.json`을 읽어 `structuredClone`으로 변형):
```js
test('draft tokens.json is valid', () => assert.deepEqual(validateTokens(load()), []));
test('reports missing required token', () => {
  const t = load(); delete t.semantic.color.text.primary;
  assert.ok(validateTokens(t).includes('Missing required token: semantic.color.text.primary'));
});
test('reports unresolved reference', () => {
  const t = load(); t.semantic.color.text.primary.$value = '{primitive.color.gray.999}';
  assert.ok(validateTokens(t).includes('Unresolved reference {primitive.color.gray.999} at semantic.color.text.primary'));
});
test('reports circular reference', () => {
  const t = load();
  t.semantic.color.border.subtle.$value = '{semantic.color.border.default}';
  t.semantic.color.border.default.$value = '{semantic.color.border.subtle}';
  assert.ok(validateTokens(t).some(e => e.startsWith('Circular reference at semantic.color.border.')));
});
test('reports low contrast', () => {
  const t = load(); t.semantic.color.text.secondary.$value = '#3A3A3C';
  assert.ok(validateTokens(t).some(e => /^Contrast \d+\.\d:1 below 4\.5:1: semantic\.color\.text\.secondary on semantic\.color\.surface\.base$/.test(e)));
});
test('reports translucent color in contrast pair', () => {
  const t = load(); t.semantic.color.surface.base.$value = '#12121280';
  assert.ok(validateTokens(t).includes('Contrast pair must be opaque: semantic.color.surface.base'));
});
test('reports non-number dimension', () => {
  const t = load(); t.semantic.space.md.$value = '16px';
  assert.ok(validateTokens(t).includes('Expected number at semantic.space.md'));
});
```

- [ ] **Step 2: 테스트 실행, 실패 확인**

Run: `cd Tools/design-tokens && npm test`
Expected: FAIL (`contrastRatio`/`validateTokens` 모듈 없음, `tokens.json` 없음)

- [ ] **Step 3: `package.json`(`"type": "module"`, devDependency `style-dictionary` 4.x 정확한 버전 고정), `contrast.js`, `required-tokens.js`, `validate.js`, `validate-cli.js`, `tokens.json` 작성**

`validateTokens`는 순서대로 검사: 필수 토큰 존재 → 참조 해석(순환 감지는 방문 집합) → `$type: number` 값이 숫자인지 → `CONTRAST_PAIRS`(해석된 값이 8자리면 alpha가 `FF`가 아닐 때 opaque 오류, 대비는 소수 첫째 자리로 내림 표기). 모든 오류를 모아 반환하고 첫 오류에서 멈추지 않는다.

- [ ] **Step 4: 테스트 실행, 통과 확인**

Run: `cd Tools/design-tokens && npm test && npm run validate`
Expected: 모든 테스트 PASS, validate exit 0

- [ ] **Step 5: 커밋**

```bash
git add Tools/design-tokens Docs/design-system/tokens/tokens.json
git commit -m "feat: 디자인 토큰 초안과 검증기 추가"
```

---

### Task 2: Swift 코드 생성과 불일치 검사

**Files:**
- Create: `Tools/design-tokens/src/naming.js`, `src/swift-format.js`, `build.js`, `check.js`
- Create: `Tools/design-tokens/config/ios-text-styles.json`
- Create (생성물, 커밋): `MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift`
- Create: `.gitattributes` (루트, `MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/*.swift text eol=lf`)
- Test: `Tools/design-tokens/test/naming.test.js`, `test/swift-format.test.js`, `test/check.test.js`

**Interfaces:**
- Consumes: `validateTokens` (Task 1). build는 검증 실패 시 생성하지 않고 exit 1.
- Produces:
  - `swiftName(segments: string[]) -> string` (lowerCamelCase, `-`·공백을 단어 경계로)
  - `formatSwift(tokens: Array<{ path: string[], $type: string, $value: any }>, textStyles: Record<string, string>) -> string`
  - `isUpToDate(committed: string, generated: string) -> boolean` (줄바꿈을 LF로 정규화 후 비교)
  - npm 스크립트: `build` (Style Dictionary로 참조 해석 → `formatSwift` 커스텀 포맷 → 생성 파일 기록), `check` (메모리에서 생성 후 커밋 파일과 비교, 다르면 `DesignTokens.swift is out of date. Run: npm run build` 출력하고 exit 1)
  - 생성 Swift API (Task 3의 타입에 의존): `DSColor.<name>: DSColorToken`, `DSSpacing.<name>: CGFloat`, `DSRadius.<name>: CGFloat`, `DSSize.<name>: CGFloat`, `DSEffect.<name>: CGFloat`, `DSTypography.<name>: DSTypographyToken`

**이름 규칙:** `semantic.<category>.<rest...>` → enum은 category별(`color`→`DSColor`, `space`→`DSSpacing`, `radius`→`DSRadius`, `size`→`DSSize`, `effect`→`DSEffect`, `typography`→`DSTypography`), 멤버 이름은 `swiftName(rest)`. 타이포그래피는 `semantic.typography.<a>.<b>.<prop>`을 스타일 `<a>.<b>` 하나로 묶는다. enum 안 멤버는 이름순 정렬, enum은 위 나열 순서.

**`config/ios-text-styles.json`:** `{"display.lg":"largeTitle","headline.md":"title2","title.md":"headline","body.lg":"body","body.md":"callout","body.sm":"subheadline","label.md":"footnote","label.sm":"caption1","mono.sm":"caption2"}`. fontFamily `SF Pro`→`.system`, `SF Mono`→`.monospaced`, 그 외는 오류.

- [ ] **Step 1: 실패하는 테스트 작성**

`test/naming.test.js`:
```js
test('camel-cases path', () => assert.equal(swiftName(['text', 'primary']), 'textPrimary'));
test('keeps inner camel case', () => assert.equal(swiftName(['text', 'onAccent']), 'textOnAccent'));
test('treats hyphen and space as boundaries', () => assert.equal(swiftName(['white-alpha', 'card fill']), 'whiteAlphaCardFill'));
test('single segment', () => assert.equal(swiftName(['md']), 'md'));
```

`test/swift-format.test.js` (최소 토큰 배열 픽스처를 직접 구성):
```js
test('emits opaque color', () => assert.match(out, /public enum DSColor \{[\s\S]*    public static let textPrimary = DSColorToken\(rgb: 0xFFFFFF, alpha: 1\.0\)/));
test('emits translucent color with 3-decimal alpha', () => assert.match(out, /public static let cardWeakFill = DSColorToken\(rgb: 0xFFFFFF, alpha: 0\.071\)/));
test('emits spacing as CGFloat', () => assert.match(out, /public enum DSSpacing \{[\s\S]*    public static let md: CGFloat = 16\n/));
test('emits typography grouped by style', () => assert.match(out,
  /public static let titleMd = DSTypographyToken\(family: \.system, size: 17, lineHeight: 22, weight: 600, letterSpacing: 0, textStyle: \.headline\)/));
test('emits negative letter spacing', () => assert.match(out, /letterSpacing: -1\.44/));
test('skips primitives', () => assert.doesNotMatch(out, /gray/i));
test('is order independent', () => assert.equal(formatSwift(shuffled, styles), formatSwift(tokens, styles)));
test('starts with generated header', () => assert.ok(out.startsWith(
  '// Generated by Tools/design-tokens. Do not edit.\n// Source: Docs/design-system/tokens/tokens.json\n\nimport CoreGraphics\n')));
test('throws on missing iOS text style', () => assert.throws(() => formatSwift(withStyle('title.xl'), styles),
  /No iOS text style mapping for typography\.title\.xl/));
test('throws on unknown font family', () => assert.throws(() => formatSwift(withFamily('Inter'), styles),
  /Unsupported fontFamily "Inter" at typography\.title\.md/));
```

`test/check.test.js`:
```js
test('identical content is up to date', () => assert.ok(isUpToDate('a\nb\n', 'a\nb\n')));
test('check ignores line-ending differences', () => assert.ok(isUpToDate('a\r\nb\r\n', 'a\nb\n')));
test('content change is out of date', () => assert.ok(!isUpToDate('a\nb\n', 'a\nc\n')));
```

- [ ] **Step 2: 테스트 실행, 실패 확인**

Run: `cd Tools/design-tokens && npm test`
Expected: FAIL (naming/swift-format/check 모듈 없음)

- [ ] **Step 3: `naming.js`, `swift-format.js`, `build.js`, `check.js`, `config/ios-text-styles.json`, `.gitattributes` 작성**

`build.js`는 Style Dictionary 4의 DTCG 입력(`source: ['../../Docs/design-system/tokens/tokens.json']`)에 transform 없이 커스텀 포맷 `swift/ds-tokens`(=`formatSwift`)를 등록해 `dictionary.allTokens`를 넘긴다. 색 alpha는 8자리 hex 마지막 바이트 / 255, 소수 셋째 자리 반올림, 정수면 `1.0` 형식. 숫자는 JS 기본 문자열(`16`, `-1.44`).

- [ ] **Step 4: 테스트 실행, 통과 확인 후 생성**

Run: `cd Tools/design-tokens && npm test && npm run build && npm run check`
Expected: 테스트 PASS, `DesignTokens.swift` 생성, check exit 0

- [ ] **Step 5: 커밋**

```bash
git add .gitattributes Tools/design-tokens MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift
git commit -m "feat: 디자인 토큰 Swift 코드 생성과 불일치 검사 추가"
```

---

### Task 3: Swift 토큰 타입과 MSDesignSystemTests (맥 필요)

**Files:**
- Create: `MusicSearch/Core/DesignSystem/Sources/Tokens/DSColorToken.swift`, `Sources/Tokens/DSTypographyToken.swift`, `Sources/Tokens/DSTypographyModifier.swift`
- Create: `MusicSearch/Core/DesignSystem/Tests/DSColorTokenTests.swift`, `Tests/DSTypographyTokenTests.swift`
- Modify: `MusicSearch/Core/Project.swift` — `MSDesignSystem` sources `["DesignSystem/**"]` → `["DesignSystem/Sources/**"]` (지금은 Tests 폴더가 프레임워크에 섞여 컴파일됨), `MSDesignSystemTests` 유닛 테스트 타깃 추가(`sources: ["DesignSystem/Tests/**"]`, 의존 `MSDesignSystem`; 기존 `MSDomainTests` 정의 형식을 따름)

**Interfaces:**
- Consumes: Task 2 생성 코드가 호출하는 이니셜라이저 시그니처 그대로.
- Produces:
  - `public struct DSColorToken: Sendable, Hashable { public init(rgb: UInt32, alpha: Double); public let red, green, blue, alpha: Double /* 0...1 */; public var color: Color; public var uiColor: UIColor }`
  - `public struct DSTypographyToken: Sendable, Hashable { public enum Family: Sendable, Hashable { case system, monospaced }; public enum TextStyle: Sendable, Hashable { case largeTitle, title2, headline, body, callout, subheadline, footnote, caption1, caption2 }; public init(family: Family, size: CGFloat, lineHeight: CGFloat, weight: Int, letterSpacing: CGFloat, textStyle: TextStyle); public func uiFont(compatibleWith traits: UITraitCollection?) -> UIFont; public func lineSpacing(for font: UIFont) -> CGFloat }`
  - `extension View { public func dsTypography(_ token: DSTypographyToken) -> some View }` — `@ScaledMetric(relativeTo:)`로 크기를 키우고 `lineSpacing`·`tracking` 적용
  - `uiFont`는 `UIFontMetrics(forTextStyle:).scaledFont(for:compatibleWith:)`로 Dynamic Type을 따른다. weight 매핑: 100 ultraLight, 200 thin, 300 light, 400 regular, 500 medium, 600 semibold, 700 bold, 800 heavy, 900 black. `lineSpacing(for:)` = `max(0, lineHeight × (font.pointSize / size) − font.lineHeight)`.

- [ ] **Step 1: 실패하는 테스트 작성**

`DSColorTokenTests.swift`:
```swift
@Suite struct DSColorTokenTests {
    @Test func decodesRGBComponents() {
        let token = DSColorToken(rgb: 0x9C9CA1, alpha: 1.0)
        #expect(token.red == 156.0 / 255.0)
        #expect(token.blue == 161.0 / 255.0)
    }
    @Test func uiColorKeepsAlpha() {
        var a: CGFloat = 0
        DSColorToken(rgb: 0xFFFFFF, alpha: 0.071).uiColor.getWhite(nil, alpha: &a)
        #expect(abs(a - 0.071) < 0.001)
    }
    @Test func generatedTokenMatchesSource() {
        #expect(DSColor.textSecondary == DSColorToken(rgb: 0x9C9CA1, alpha: 1.0))
    }
}
```

`DSTypographyTokenTests.swift`:
```swift
@Suite struct DSTypographyTokenTests {
    let large = UITraitCollection(preferredContentSizeCategory: .large)
    let ax3 = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)

    @Test func defaultSizeMatchesToken() {
        #expect(DSTypography.titleMd.uiFont(compatibleWith: large).pointSize == 17)
    }
    @Test func scalesUpAtAccessibilitySizes() {
        #expect(DSTypography.titleMd.uiFont(compatibleWith: ax3).pointSize > 17)
    }
    @Test func mapsWeight() {
        let traits = DSTypography.titleMd.uiFont(compatibleWith: large).fontDescriptor.object(forKey: .traits) as? [UIFontDescriptor.TraitKey: Any]
        #expect(traits?[.weight] as? CGFloat == UIFont.Weight.semibold.rawValue)
    }
    @Test func monospacedFamily() {
        #expect(DSTypography.monoSm.uiFont(compatibleWith: large).fontDescriptor.symbolicTraits.contains(.traitMonoSpace))
    }
    @Test(arguments: [UIContentSizeCategory.extraSmall, .large, .accessibilityExtraExtraExtraLarge])
    func lineSpacingIsNeverNegative(_ category: UIContentSizeCategory) {
        let token = DSTypography.displayLg
        let font = token.uiFont(compatibleWith: UITraitCollection(preferredContentSizeCategory: category))
        #expect(token.lineSpacing(for: font) >= 0)
    }
}
```

- [ ] **Step 2: 테스트 실행, 실패 확인**

Run: `tuist generate && tuist test MSDesignSystemTests`
Expected: 컴파일 실패 (`DSColorToken`, `DSTypographyToken` 없음)

- [ ] **Step 3: 세 Swift 파일 작성, `Project.swift` 수정**

- [ ] **Step 4: 테스트 실행, 통과 확인**

Run: `tuist generate && tuist test MSDesignSystemTests && tuist build MusicSearch`
Expected: 테스트 PASS, 앱 빌드 성공 (기존 `CustomColor` 사용처 영향 없음)

- [ ] **Step 5: 커밋**

```bash
git add MusicSearch/Core/Project.swift MusicSearch/Core/DesignSystem
git commit -m "feat: 디자인 토큰 Swift 타입과 테스트 타깃 추가"
```

---

### Task 4: 컴포넌트 명세 문서와 디자인 시스템 안내

**Files:**
- Create: `Docs/design-system/README.md`
- Create: `Docs/design-system/components/<Name>.md` × 15 (`TrackRow`, `TrackCard`, `Artwork`, `Chip`, `SearchField`, `Button`, `SegmentedControl`, `SectionHeader`, `EmptyState`, `LoadingIndicator`, `Toast`, `RankBadge`, `TrendIndicator`, `GlassContainer`, `BlurredBackdrop`)
- Modify: `Docs/README.md` (구조 트리에 `design-system/` 추가, ADR 목록을 실제 0001~0007로 갱신)

**Interfaces:**
- Consumes: Task 1 토큰 이름.
- Produces: Figma 컴포넌트·변형 속성 이름(Task 5가 그대로 사용). 아래 표가 기준이다.

| 컴포넌트 | Figma 변형 속성 (이름=값들) |
|---|---|
| TrackRow | `size=compact\|regular`, `state=default\|playing\|saved`, `surface=weak\|medium` |
| TrackCard | `size=medium\|large`, `state=default\|playing\|saved` |
| Artwork | `size=compact\|regular\|large`, `content=image\|placeholder` |
| Chip | `kind=filter\|tag\|input`, `selected=false\|true` |
| SearchField | `state=empty\|focused\|filled` |
| Button | `kind=primary\|secondary\|destructive\|icon\|floating`, `state=default\|pressed\|disabled\|loading` |
| SegmentedControl | `content=text\|icon` (시스템 컨트롤, 외형 커스텀 없음 — 사용 규칙만 문서화) |
| SectionHeader | `action=false\|true` |
| EmptyState | `action=false\|true` |
| LoadingIndicator | `kind=inline\|fullscreen` |
| Toast | `kind=info\|success\|error`, `action=false\|true` |
| RankBadge | `rank=1\|2\|3\|other` |
| TrendIndicator | `trend=up\|down\|flat` |
| GlassContainer | `strength=weak\|medium` |
| BlurredBackdrop | `source=image\|gradient` |

**문서 템플릿 (각 컴포넌트 공통 섹션):** 목적 / 대체 대상(스펙 §4 표의 기존 파일) / 해부도(구성 요소 목록) / 변형·상태(위 표) / 사용 토큰(semantic 경로) / 접근성(VoiceOver 라벨 규칙, 최소 터치 44pt, Dynamic Type 동작) / 관련 정책(해당 시: TrackRow·TrackCard → COM-009, ARC-016; Chip → ARC-017) / 제스처 비고("제스처는 컴포넌트 밖, 셀이 처리") / Figma 링크(Task 5에서 채움) / Android 매핑 메모(한 줄).

**README 내용:** 진행 흐름(Figma → `tokens.json` → `DesignTokens.swift`), 이름 대응 규칙(Global Constraints의 마지막 줄), 명령(`npm test`, `npm run validate`, `npm run build`, `npm run check`, Task 6의 `npm run import`), Figma 파일 링크(Task 5에서 채움), 글래스 적용 범위(시스템 크롬은 Apple Liquid Glass, 콘텐츠 카드는 자체 표면 스타일 — 표면 스타일은 `GlassContainer` 한 곳에서만 정의).

- [ ] **Step 1: 문서 작성** — 15개 컴포넌트 문서, README, `Docs/README.md` 수정
- [ ] **Step 2: 검증** — 컴포넌트 문서에 적힌 모든 `semantic.*` 경로가 `tokens.json`에 있는지 확인

Run: `grep -rhoE "semantic\.[a-zA-Z.]+" Docs/design-system/components | sort -u` 결과를 `Tools/design-tokens`의 `REQUIRED_TOKENS`·타이포 경로와 대조
Expected: 문서에만 있고 토큰에 없는 경로 0개

- [ ] **Step 3: 커밋**

```bash
git add Docs/design-system Docs/README.md
git commit -m "docs: 디자인 시스템 컴포넌트 명세와 안내 문서 추가"
```

---

### Task 5: Figma 초안 (사용자 참여 필요)

**Files:**
- Modify: `Docs/design-system/README.md`, `Docs/design-system/components/*.md` (Figma 링크 채움)

**Interfaces:**
- Consumes: `tokens.json`(Task 1), 컴포넌트 변형 표(Task 4).
- Produces: Figma 파일 "MusicSearch Design System". 변수 컬렉션 `primitive`, `semantic` (각각 모드 1개 `dark`), 변수 이름은 JSON 경로에서 컬렉션 이름을 뺀 `/` 구분(`color/text/primary`). `semantic` 변수는 `primitive` 변수를 별칭(alias)으로 참조. 텍스트 스타일 `display/lg` 등 9개는 해당 `typography/*` 변수에 바인딩. 페이지 `Tokens`, `Components`, `Screens`.

- [ ] **Step 1: 사용자에게 Figma 커넥터 로그인 요청** (`mcp__claude_ai_Figma__authenticate`), 로그인 후 노출된 도구 목록 확인
- [ ] **Step 2: 쓰기 가능 여부 판정** — 변수 생성·컴포넌트 생성·프레임 생성 도구가 모두 있으면 커넥터 경로, 하나라도 없으면 수동 경로. 판정 결과를 사용자에게 알림
- [ ] **Step 3a (커넥터 경로): Figma 파일 생성** — 변수 → 텍스트 스타일 → `Components` 페이지(Task 4 표의 변형 속성 그대로, 모든 색·간격·모서리는 변수 바인딩) → `Screens` 페이지(Chart, TrackSearch, Archive, MusicDigging을 컴포넌트 인스턴스로 조립)
- [ ] **Step 3b (수동 경로):** `Docs/design-system/README.md`에 "Figma 구성 절차" 절을 추가(변수 생성 순서, 컬렉션·모드·이름 규칙, 텍스트 스타일 바인딩, 컴포넌트 변형 속성 표 참조)하고 사용자가 그 절차로 Figma를 만든다
- [ ] **Step 4: 검증** — Figma 변수 목록을 읽어(커넥터) 또는 사용자가 내보낸 파일로 `tokens.json`의 모든 경로가 Figma에 같은 이름으로 존재하는지 대조

Expected: 누락·여분 0개, 15개 컴포넌트와 4개 화면 존재

- [ ] **Step 5: README와 컴포넌트 문서에 Figma 링크 기입 후 커밋**

```bash
git add Docs/design-system
git commit -m "docs: 디자인 시스템 Figma 초안 링크 추가"
```

---

### Task 6: Figma → JSON 가져오기와 ADR

**Files:**
- Create: `Tools/design-tokens/src/import.js`, `import-cli.js`
- Create: `Tools/design-tokens/test/fixtures/figma-export/` (Task 5 Figma에서 실제로 내보낸 파일들, 변경 없이 그대로)
- Create: `Docs/adr/ADR-0008-figma-ssot-and-token-codegen.md` (adr-manager 스킬 절차)
- Modify: `Docs/design-system/README.md` (선택한 내보내기 방법과 절차), `Docs/README.md` (ADR 목록에 0008 추가)
- Test: `Tools/design-tokens/test/import.test.js`

**Interfaces:**
- Consumes: `validateTokens`(Task 1). Task 5 Figma 파일.
- Produces:
  - `importTokens(exports: object[]) -> object` — 내보낸 파일들(컬렉션별일 수 있음)을 `{ primitive, semantic }` 하나로 합치고, 모든 객체 키를 정렬하고, 색을 대문자 6/8자리 hex로(alpha `FF`면 6자리), 숫자를 소수 셋째 자리로 반올림하고, `$extensions`·`$description`을 제거한다. 별칭은 `{primitive.…}` 참조 문자열로 바꾼다.
  - npm 스크립트 `import` (`node import-cli.js <파일들...>`): `importTokens` → `validateTokens` → 통과 시 `tokens.json`을 `JSON.stringify(x, null, 2) + '\n'`으로 기록, 실패 시 오류 출력·exit 1·파일 미변경

**내보내기 방법 선택:** Figma 기본 변수 내보내기(DTCG JSON)가 사용 가능하면 그것을, 아니면 Tokens Studio 플러그인(DTCG 형식 설정)으로 한다. Figma REST Variables API는 쓰지 않는다. 선택한 방법을 README에 단계별로 적는다.

- [ ] **Step 1: Task 5 Figma에서 선택한 방법으로 내보내 픽스처 폴더에 저장**
- [ ] **Step 2: 실패하는 테스트 작성**

```js
test('round trip is byte-identical', () => {
  const imported = importTokens(loadFixtures());
  assert.equal(JSON.stringify(imported, null, 2) + '\n', readFileSync(TOKENS_PATH, 'utf8').replace(/\r\n/g, '\n'));
});
test('normalizes float noise', () => {
  const ex = loadFixtures(); setNumber(ex, 'semantic', 'space/md', 16.0000001);
  assert.equal(importTokens(ex).semantic.space.md.$value, 16);
});
test('normalizes color case and opaque alpha', () => {
  const ex = loadFixtures(); setColor(ex, 'primitive', 'color/gray/100', '#121212ff');
  assert.equal(importTokens(ex).primitive.color.gray['100'].$value, '#121212');
});
test('import fails when a required token disappears', () => {
  const ex = loadFixtures(); removeVariable(ex, 'semantic', 'color/text/primary');
  const r = spawnSync('node', ['import-cli.js', ...writeTemp(ex)], { cwd: TOOL_DIR, encoding: 'utf8' });
  assert.equal(r.status, 1);
  assert.match(r.stderr, /Missing required token: semantic\.color\.text\.primary/);
});
```
`setNumber`/`setColor`/`removeVariable`/`writeTemp`는 실제 내보내기 형식에 맞춰 테스트 파일 안에 작성한다. `import-cli`가 실패 시 `tokens.json`을 바꾸지 않는지도 같은 테스트에서 수정 시각 비교로 확인한다.

- [ ] **Step 3: 테스트 실행, 실패 확인**

Run: `cd Tools/design-tokens && npm test`
Expected: FAIL (`importTokens` 없음)

- [ ] **Step 4: `import.js`, `import-cli.js` 작성**
- [ ] **Step 5: 테스트 실행, 통과 확인**

Run: `cd Tools/design-tokens && npm test && npm run import -- test/fixtures/figma-export/* && npm run build && npm run check && git diff --exit-code Docs/design-system/tokens/tokens.json`
Expected: 테스트 PASS, `tokens.json`·`DesignTokens.swift` 변경 없음

- [ ] **Step 6: ADR-0008 작성** (adr-manager 스킬): 결정 = Figma를 디자인 SSOT로, DTCG JSON을 중간 산출물로, Style Dictionary로 플랫폼 코드 생성(생성물 커밋). 대안 = JSON SSOT / 코드 SSOT / Figma Dev Mode 수동 전사. 근거 = 스펙 §1·§4.
- [ ] **Step 7: 커밋**

```bash
git add Tools/design-tokens Docs/adr/ADR-0008-figma-ssot-and-token-codegen.md Docs/design-system/README.md Docs/README.md
git commit -m "feat: Figma 토큰 가져오기와 ADR-0008 추가"
```

---

### Task 7: Figma 확정 게이트 (사용자 작업)

**Files:**
- Modify: `Docs/design-system/tokens/tokens.json`, `MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift` (import·build 결과로만)
- Modify: `Docs/superpowers/specs/2026-10-23-design-system-design.md` (상태 `초안` → `확정`, 확정일)

- [ ] **Step 1: 사용자가 Figma에서 토큰·컴포넌트·화면을 다듬고 "확정"이라고 알림**
- [ ] **Step 2: 다시 내보내고 반영**

Run: `cd Tools/design-tokens && npm run import -- <내보낸 파일들> && npm run build && npm run check`
Expected: validate 통과(대비 실패 시 사용자에게 어떤 쌍이 몇 :1인지 보고하고 Figma 수정 요청), check exit 0

- [ ] **Step 3: 맥에서 회귀 확인**

Run: `tuist generate && tuist test MSDesignSystemTests && tuist build MusicSearch`
Expected: PASS (`generatedTokenMatchesSource`가 값 변경으로 실패하면 기대값을 확정 값으로 갱신)

- [ ] **Step 4: 스펙 상태 갱신 후 커밋**

```bash
git add Docs/design-system/tokens/tokens.json MusicSearch/Core/DesignSystem/Sources/Tokens/Generated Docs/superpowers/specs/2026-10-23-design-system-design.md
git commit -m "feat: Figma 확정 디자인 토큰 반영"
```

- [ ] **Step 5: 후속 계획 작성** — superpowers:writing-plans로 `design-system-components`(SwiftUI 컴포넌트 15개 + 카탈로그 Example 앱), 이어서 `design-system-migration`(기능별 이전) 계획을 확정된 Figma와 컴포넌트 명세를 근거로 작성
