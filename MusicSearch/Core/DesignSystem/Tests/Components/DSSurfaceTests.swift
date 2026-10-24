import Testing
@testable import MSDesignSystem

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
