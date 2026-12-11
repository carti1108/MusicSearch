import Foundation
import MSDesignSystem
import SharedArchiveDomain
import SwiftUI

/// 보기마다 같은 항목 동작: 탭하면 수정(ARC-004), 길게 누르면 삭제.
struct ArchiveItemActions {
    let select: (ArchiveItemID) -> Void
    let delete: (ArchiveItemID) -> Void
}

extension View {
    func archiveItemActions(_ id: ArchiveItemID, _ actions: ArchiveItemActions) -> some View {
        Button { actions.select(id) } label: { contentShape(Rectangle()) }
            .buttonStyle(DSPressStyle(.subtle))
            .contextMenu {
                Button("삭제", systemImage: "trash", role: .destructive) { actions.delete(id) }
            }
    }
}

/// 커버 아래 제목·아티스트를 붙인 타일. 선반·벽·타임라인이 같이 쓴다.
struct ArchiveCoverTile: View {
    let item: ArchiveItem
    let side: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            DSArtwork(item.artworkSource, size: .large(side))
            Text(item.title)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textPrimary.color)
            Text(item.artist)
                .dsTypography(DSTypography.labelSm)
                .foregroundStyle(DSColor.textSecondary.color)
        }
        .lineLimit(1)
        .frame(width: side, alignment: .leading)
    }
}
