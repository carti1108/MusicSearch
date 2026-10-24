import Testing
@testable import MSDesignSystem

@Suite struct DSChipTests {
    @Test func selectedFilterIsInverted() {
        #expect(DSChipStyle(kind: .filter(isSelected: true)) == DSChipStyle(fill: DSColor.accentPrimary, foreground: DSColor.textOnAccent, typography: DSTypography.labelMd))
    }

    @Test func tagIsSmall() {
        #expect(DSChipStyle(kind: .tag).typography == DSTypography.labelSm)
    }

    @Test func removeLabel() {
        #expect(DSChip.removeAccessibilityLabel(for: "R&B") == "R&B 삭제")
    }
}
