import MSDesignSystem
import SwiftUI

struct GlassContainerPage: View {
    var body: some View {
        CatalogPage(title: "GlassContainer") {
            ForEach([("weak", DSSurfaceStrength.weak), ("medium", .medium)], id: \.0) { name, strength in
                CatalogSection(label: "strength=\(name)") {
                    DSGlassContainer(strength: strength) {
                        Text("카드 표면 \(name)")
                            .dsTypography(DSTypography.bodyMd)
                            .foregroundStyle(DSColor.textPrimary.color)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .background(DSBlurredBackdrop(.weather(.clear)))
    }
}
