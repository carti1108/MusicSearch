import Testing
import UIKit
@testable import MSDesignSystem

@MainActor @Suite struct DSSegmentedStyleTests {
    @Test func selectedSegmentIsWhite() {
        let control = UISegmentedControl(items: ["A", "B"])
        control.applyDSStyle()
        #expect(control.selectedSegmentTintColor == DSColor.accentPrimary.uiColor)
    }
}
