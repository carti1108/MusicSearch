import MSDesignSystem
import SharedArchiveDomain
import SwiftUI

/// 앨범 벽 보기: 3열 커버 격자.
struct ArchiveGridView: View {
    let items: [ArchiveItem]
    let actions: ArchiveItemActions

    private static let columnCount = 3

    var body: some View {
        GeometryReader { proxy in
            let spacing = DSSpacing.sm
            let side = (proxy.size.width - DSSpacing.md * 2 - spacing * CGFloat(Self.columnCount - 1))
                / CGFloat(Self.columnCount)
            ScrollView {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.fixed(side), spacing: spacing), count: Self.columnCount),
                    spacing: DSSpacing.md
                ) {
                    ForEach(items) { item in
                        ArchiveCoverTile(item: item, side: side)
                            .archiveItemActions(item.id, actions)
                    }
                }
                .padding(.horizontal, DSSpacing.md)
                .padding(.vertical, DSSpacing.sm)
                .padding(.bottom, 88)
            }
        }
    }
}
