import Testing
import UIKit
@testable import MSDesignSystem

@Suite struct DSColorTokenTests {
    @Test func decodesRGBComponents() {
        let token = DSColorToken(rgb: 0x9C9CA1, alpha: 1.0)
        #expect(token.red == 156.0 / 255.0)
        #expect(token.blue == 161.0 / 255.0)
    }

    @Test func generatedTokenMatchesSource() {
        #expect(DSColor.textSecondary == DSColorToken(rgb: 0x9C9CA1, alpha: 1.0))
    }
}
