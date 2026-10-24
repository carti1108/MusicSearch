import MSDesignSystem
import SwiftUI
import UIKit

struct SegmentedControlPage: View {
    var body: some View {
        CatalogPage(title: "SegmentedControl") {
            CatalogSection(label: "UISegmentedControl.applyDSStyle()") {
                StyledSegmentedControl(items: ["국내", "해외"])
            }
            CatalogSection(label: "3 segments") {
                StyledSegmentedControl(items: ["전체", "R&B", "Pop"])
            }
        }
    }
}

private struct StyledSegmentedControl: UIViewRepresentable {
    let items: [String]

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: items)
        control.selectedSegmentIndex = 0
        control.applyDSStyle()
        return control
    }

    func updateUIView(_ uiView: UISegmentedControl, context: Context) {}
}
