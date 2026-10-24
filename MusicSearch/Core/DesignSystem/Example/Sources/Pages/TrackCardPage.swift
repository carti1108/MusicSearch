import MSDesignSystem
import SwiftUI

struct TrackCardPage: View {
    var body: some View {
        CatalogPage(title: "TrackCard") {
            CatalogSection(label: "layout=overlay, size=large / medium") {
                ScrollView(.horizontal) {
                    HStack(spacing: DSSpacing.md) {
                        DSTrackCard(title: "Alison", subtitle: "Slowdive", artwork: Sample.artwork(30), layout: .overlay)
                        DSTrackCard(title: "Alison", subtitle: "Slowdive", artwork: Sample.artwork(31), layout: .overlay, size: .medium, state: .playing)
                        DSTrackCard(title: "Alison", subtitle: "Slowdive", artwork: Sample.artwork(32), layout: .overlay, size: .medium, state: .saved)
                    }
                }
            }
            CatalogSection(label: "layout=caption, size=large / medium") {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: DSSpacing.md) {
                        DSTrackCard(title: "Love on the Brain", subtitle: "Rihanna", artwork: Sample.artwork(33), layout: .caption)
                        DSTrackCard(title: "Love on the Brain", subtitle: "Rihanna", artwork: Sample.artwork(34), layout: .caption, size: .medium, state: .playing)
                        DSTrackCard(title: "Love on the Brain", subtitle: "Rihanna", artwork: Sample.artwork(35), layout: .caption, size: .medium, state: .saved)
                    }
                }
            }
        }
    }
}
