import MSDesignSystem
import SwiftUI

struct TrendIndicatorPage: View {
    var body: some View {
        CatalogPage(title: "TrendIndicator") {
            CatalogSection(label: "trend=up / down / flat (폭 32 고정)") {
                HStack(spacing: DSSpacing.md) {
                    DSTrendIndicator(.up(3))
                    DSTrendIndicator(.down(12))
                    DSTrendIndicator(.flat)
                }
            }
        }
    }
}
