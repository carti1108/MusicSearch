import Foundation
import MSDesignSystem
import SharedArchiveDomain
import SwiftUI

/// 보기마다 같은 항목 동작: 탭하면 수정(ARC-004), 길게 누르면 듣기(ARC-023)·삭제(ARC-005).
struct ArchiveItemActions {
    let select: (ArchiveItemID) -> Void
    let delete: (ArchiveItemID) -> Void
    /// `{앱 이름}에서 듣기`.
    let listenTitle: String
    /// 고른 앱으로 열 주소. 없으면 메뉴에 듣기를 두지 않는다.
    let listenURL: (ArchiveItemID) -> URL?
    /// 고른 앱 말고 열 수 있는 앱들(`다른 앱에서 듣기` 하위 메뉴).
    let otherListens: (ArchiveItemID) -> [ListenOption]
    let open: (URL) -> Void
}

extension View {
    func archiveItemActions(_ id: ArchiveItemID, _ actions: ArchiveItemActions) -> some View {
        Button { actions.select(id) } label: { contentShape(Rectangle()) }
            .buttonStyle(DSPressStyle(.subtle))
            .archiveItemMenu(id, actions)
    }

    /// 듣기를 위에, 삭제를 맨 끝에 빨간색으로 둔다(HIG 컨텍스트 메뉴, ARC-005).
    func archiveItemMenu(_ id: ArchiveItemID, _ actions: ArchiveItemActions) -> some View {
        contextMenu {
            if let url = actions.listenURL(id) {
                Button(actions.listenTitle, systemImage: "play") { actions.open(url) }
            }
            let others = actions.otherListens(id)
            if !others.isEmpty {
                Menu(MusicAppDisplay.otherListenTitle, systemImage: "arrow.up.forward.app") {
                    ForEach(others, id: \.self) { option in
                        Button(option.title) { actions.open(option.url) }
                    }
                }
            }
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
