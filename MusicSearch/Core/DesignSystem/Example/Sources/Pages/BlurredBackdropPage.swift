import MSDesignSystem
import SwiftUI

struct BlurredBackdropPage: View {
    private static let previewHeight: CGFloat = 160

    var body: some View {
        CatalogPage(title: "BlurredBackdrop") {
            preview("source=artwork", .artwork(Sample.artwork(7)))
            ForEach(DSWeatherBackdrop.allCases, id: \.self) { weather in
                preview("source=weather(\(weather))", .weather(weather))
            }
            preview("source=dark", .dark)
        }
    }

    private func preview(_ label: String, _ source: DSBackdropSource) -> some View {
        CatalogSection(label: label) {
            DSBlurredBackdrop(source)
                .frame(height: Self.previewHeight)
                .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg, style: .continuous))
        }
    }
}
