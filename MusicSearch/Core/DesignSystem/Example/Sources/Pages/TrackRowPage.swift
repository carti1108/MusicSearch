import MSDesignSystem
import SwiftUI

struct TrackRowPage: View {
    var body: some View {
        CatalogPage(title: "TrackRow") {
            CatalogSection(label: "차트: size=compact, rank+trend") {
                VStack(spacing: DSSpacing.xs) {
                    DSTrackRow(title: "Beauty and a Beat", subtitle: "Justin Bieber", artwork: Sample.artwork(40), size: .compact, rank: 4, trend: .down(2), showsMore: false)
                    DSTrackRow(title: "Espresso", subtitle: "Sabrina Carpenter", artwork: Sample.artwork(41), size: .compact, rank: 5, trend: .up(3), showsMore: false)
                    DSTrackRow(title: "APT.", subtitle: "ROSÉ & Bruno Mars", artwork: Sample.artwork(42), size: .compact, rank: 6, trend: .flat, showsMore: false)
                }
            }
            CatalogSection(label: "보관함: meta, state=saved") {
                DSTrackRow(title: "E85", subtitle: "Don Toliver", artwork: Sample.artwork(43), state: .saved, meta: DSTrackRowMeta(genre: "R&B", rating: 4.5))
            }
            CatalogSection(label: "검색: trailing (default / playing)") {
                VStack(spacing: DSSpacing.xs) {
                    DSTrackRow(title: "Hype Boy", subtitle: "NewJeans", artwork: Sample.artwork(44))
                    DSTrackRow(title: "Ditto", subtitle: "NewJeans", artwork: Sample.artwork(45), state: .playing)
                }
            }
            CatalogSection(label: "긴 제목 · 이미지 없음") {
                DSTrackRow(title: "A Very Long Track Title That Should Truncate Nicely", subtitle: "Some Artist With A Long Name", artwork: .remote(nil))
            }
        }
    }
}
