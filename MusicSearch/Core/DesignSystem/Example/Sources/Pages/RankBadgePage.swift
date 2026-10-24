import MSDesignSystem
import SwiftUI

struct RankBadgePage: View {
    var body: some View {
        CatalogPage(title: "RankBadge") {
            CatalogSection(label: "kind=list") {
                HStack {
                    DSRankBadge(rank: 4, kind: .list)
                    DSRankBadge(rank: 27, kind: .list)
                }
            }
            CatalogSection(label: "kind=podium (1위 / 2·3위)") {
                HStack(spacing: DSSpacing.lg) {
                    DSRankBadge(rank: 1, kind: .podium)
                    DSRankBadge(rank: 2, kind: .podium)
                    DSRankBadge(rank: 3, kind: .podium)
                }
            }
        }
    }
}
