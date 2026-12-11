import Testing
@testable import MSDesignSystem

@Suite struct DSButtonTests {
    @Test func primaryIsWhiteCapsule() {
        let a = DSButtonAppearance(kind: .primary, isEnabled: true)
        #expect(a.background == .color(DSColor.accentPrimary))
        #expect(a.foreground == DSColor.textOnAccent)
        #expect(a.minSide == DSSize.touchTarget)
    }

    @Test func secondaryIsGlass() {
        #expect(DSButtonAppearance(kind: .secondary, isEnabled: true).background == .glass)
    }

    @Test func disabledIsDimmed() {
        let a = DSButtonAppearance(kind: .destructive, isEnabled: false)
        #expect(a.background == .color(DSColor.surfaceOverlay))
        #expect(a.foreground == DSColor.textDisabled)
    }

    @Test func 떠있는버튼일때_배경은_강조색글래스인지() {
        // when / then
        #expect(DSButtonAppearance(iconKind: .floating).background == .tintedGlass(DSColor.accentPrimary))
        #expect(DSPressEffect.forButton(background: .tintedGlass(DSColor.accentPrimary), supportsInteractiveGlass: true) == .none)
    }

    @Test func floatingIs56() {
        #expect(DSButtonAppearance(iconKind: .floating).minSide == 56)
    }

    @Test func loadingSuppressesAction() {
        #expect(DSButton.performsAction(isLoading: true) == false)
    }
}
