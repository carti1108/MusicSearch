import Testing
import UIKit
@testable import MSDesignSystem

@Suite @MainActor struct DSSegmentedStyleTests {
    @Test func 스타일을적용하면_선택색이모드별강조색인지() {
        // given
        let control = UISegmentedControl(items: ["A", "B"])

        // when
        control.applyDSStyle()

        // then
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            #expect(
                control.selectedSegmentTintColor?.resolvedColor(with: traits)
                    == DSColor.accentPrimary.uiColor.resolvedColor(with: traits)
            )
        }
    }
}
