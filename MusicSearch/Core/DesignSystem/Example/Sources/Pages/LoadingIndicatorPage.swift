import MSDesignSystem
import SwiftUI

struct LoadingIndicatorPage: View {
    private static let previewHeight: CGFloat = 160

    var body: some View {
        CatalogPage(title: "LoadingIndicator") {
            CatalogSection(label: "kind=inline") {
                DSLoadingIndicator()
            }
            CatalogSection(label: "kind=fullscreen") {
                ZStack {
                    DSTrackRow(title: "Hype Boy", subtitle: "NewJeans", artwork: Sample.artwork(4))
                    DSLoadingIndicator(kind: .fullscreen)
                }
                .frame(height: Self.previewHeight)
                .clipped()
            }
        }
    }
}
