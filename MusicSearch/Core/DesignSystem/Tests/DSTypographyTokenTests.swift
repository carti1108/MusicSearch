import Testing
import UIKit
@testable import MSDesignSystem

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

    @Test func 기본글꼴토큰일때_굵기에맞는프리텐다드인지() {
        #expect([DSTypography.titleMd, DSTypography.bodyMd].map { $0.uiFont(compatibleWith: large).fontName } == ["Pretendard-SemiBold", "Pretendard-Regular"])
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
