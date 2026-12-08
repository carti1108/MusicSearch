import Testing
import UIKit
@testable import MSDesignSystem

@Suite struct DSColorTokenTests {
    @Test func decodesRGBComponents() {
        let value = DSColorValue(rgb: 0x9C9CA1, alpha: 1.0)
        #expect(value.red == 156.0 / 255.0)
        #expect(value.blue == 161.0 / 255.0)
    }

    @Test func generatedTokenMatchesSource() {
        #expect(DSColor.textSecondary.dark == DSColorValue(rgb: 0x9C9C9C, alpha: 1.0))
        #expect(DSColor.textSecondary.light == DSColorValue(rgb: 0x575757, alpha: 1.0))
    }

    @Test func 라이트모드면_라이트값과알파로그리는지() {
        // given
        let token = DSColorToken(
            dark: DSColorValue(rgb: 0xFFFFFF, alpha: 0.071),
            light: DSColorValue(rgb: 0x000000, alpha: 0.04)
        )

        // when
        let resolved = token.uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))

        // then
        var white: CGFloat = 1
        var alpha: CGFloat = 0
        resolved.getWhite(&white, alpha: &alpha)
        #expect(white < 0.001)
        #expect(abs(alpha - 0.04) < 0.001)
    }

    @Test func 다크모드면_다크값과알파로그리는지() {
        // given
        let token = DSColorToken(
            dark: DSColorValue(rgb: 0xFFFFFF, alpha: 0.071),
            light: DSColorValue(rgb: 0x000000, alpha: 0.04)
        )

        // when
        let resolved = token.uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))

        // then
        var white: CGFloat = 0
        var alpha: CGFloat = 0
        resolved.getWhite(&white, alpha: &alpha)
        #expect(white > 0.999)
        #expect(abs(alpha - 0.071) < 0.001)
    }
}
