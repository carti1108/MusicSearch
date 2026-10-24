import MSDesignSystem
import SwiftUI

struct ArtworkPage: View {
    var body: some View {
        CatalogPage(title: "Artwork") {
            CatalogSection(label: "size=compact / regular / large(120)") {
                HStack(spacing: DSSpacing.md) {
                    DSArtwork(Sample.artwork(1), size: .compact)
                    DSArtwork(Sample.artwork(2), size: .regular)
                    DSArtwork(Sample.artwork(3), size: .large(120))
                }
            }
            CatalogSection(label: "placeholder (URL 없음 · 실패 · 잘못된 데이터)") {
                HStack(spacing: DSSpacing.md) {
                    DSArtwork(.remote(nil), size: .regular)
                    DSArtwork(.remote(URL(string: "https://invalid.test/x.jpg")), size: .regular)
                    DSArtwork(.data(Data([0x00])), size: .regular)
                }
            }
        }
    }
}
