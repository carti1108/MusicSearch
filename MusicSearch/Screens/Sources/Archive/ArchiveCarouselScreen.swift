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
                contextMenu: itemMenu
            )
            .frame(height: Self.cardSize.height)
            if let centered {
                // 가운데 카드가 바뀌면 평점·장르를 서서히 바꾼다.
                detail(centered)
                    .id(centered.id)
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
        }
        .animation(.easeInOut(duration: Self.detailCrossfadeDuration), value: centeredID)
        // 가운데 카드가 바뀔 때마다 짚는다. 처음 자리 잡을 때는 뺀다.
        .sensoryFeedback(.selection, trigger: centeredID) { old, _ in old != nil }
    }

    private static let detailCrossfadeDuration: TimeInterval = 0.2
    private static let cardSize = DSTrackCard.frameSize(layout: .overlay, size: .medium)

    /// 듣기를 위에, 삭제를 맨 끝에 둔다(ARC-005, ARC-023).
    private func itemMenu(_ id: ArchiveItemID) -> UIMenu? {
        let actions = actions
        var children: [UIMenuElement] = []
        if let url = actions.listenURL(id) {
            children.append(UIAction(title: actions.listenTitle, image: UIImage(systemName: "play")) { _ in actions.open(url) })
        }
        let others = actions.otherListens(id).map { option in
            UIAction(title: option.title) { _ in actions.open(option.url) }
        }
        if !others.isEmpty {
            children.append(UIMenu(title: MusicAppDisplay.otherListenTitle, image: UIImage(systemName: "arrow.up.forward.app"), children: others))
        }
        children.append(UIAction(title: "삭제", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in actions.delete(id) })
        return UIMenu(children: children)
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
    }
}
