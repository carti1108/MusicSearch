import Testing
import UIKit
@testable import MSDesignSystem

@Suite struct DSIconTests {
    @Test(arguments: DSIcon.allCases)
    func resolvesSystemSymbol(_ icon: DSIcon) {
        #expect(icon.uiImage != nil)
    }
}
