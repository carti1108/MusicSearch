import MSDesignSystem
import SharedArchiveDomain
import SwiftUI
import UIKit

/// 캐러셀 보기: 커버 캐러셀과 가운데 앨범의 평점·세부장르(ARC-021).
struct ArchiveCarouselScreen: View {
    let items: [ArchiveItem]
    @Binding var centeredID: ArchiveItemID?
    let actions: ArchiveItemActions

    private var centered: ArchiveItem? {
        items.first { $0.id == centeredID } ?? items.first
    }

    var body: some View {
        VStack(spacing: DSSpacing.lg) {
            Spacer(minLength: 0)
            CoverCarousel(
                items: items,
                centeredID: $centeredID,
                cardSize: Self.cardSize,
                card: { item in
                    DSTrackCard(
                        title: item.title, subtitle: item.subtitleText, artwork: item.artworkSource,
                        layout: .overlay, size: .medium
                    )
                },
                onSelect: actions.select,
                contextMenu: deleteMenu
            )
            .frame(height: Self.cardSize.height)
            if let centered {
                detail(centered)
            }
            Spacer(minLength: 0)
        }
    }

    private static let cardSize = DSTrackCard.frameSize(layout: .overlay, size: .medium)

    private func deleteMenu(_ id: ArchiveItemID) -> UIMenu? {
        let delete = actions.delete
        return UIMenu(children: [
            UIAction(title: "삭제", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in delete(id) },
        ])
    }

    private func detail(_ item: ArchiveItem) -> some View {
        VStack(spacing: DSSpacing.xs) {
            Text(item.ratingText)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.accentTint.color)
            HStack(spacing: DSSpacing.xs) {
                ForEach(item.genreIDs, id: \.self) { genre in
                    DSChip(genre, kind: .filter(isSelected: false))
                }
            }
        }
        .animation(nil, value: item.id)
    }
}
