import MSDesignSystem
import SharedArchiveDomain
import SwiftUI

/// 화면 상단 막대. 왼쪽 버튼(뒤로·닫기)은 Shared에 알리는 동작을 부른다.
struct ScreenHeader<Trailing: View>: View {
    enum Leading {
        case none
        case back(() -> Void)
        case close(() -> Void)
    }

    let title: String
    var leading: Leading = .none
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            switch leading {
            case .none:
                EmptyView()
            case let .back(action):
                DSIconButton(.back, kind: .glass, accessibilityLabel: "뒤로", action: action)
            case let .close(action):
                DSIconButton(.close, kind: .glass, accessibilityLabel: "닫기", action: action)
            }
            Text(title)
                .dsTypography(DSTypography.headlineMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .lineLimit(1)
            Spacer()
            trailing()
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.xs)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: String, leading: Leading = .none) {
        self.init(title: title, leading: leading) { EmptyView() }
    }
}

/// 아카이브 항목 한 줄. 앨범이면 종류를 표시한다.
struct ArchiveItemRow: View {
    let item: ArchiveItem

    var body: some View {
        DSTrackRow(
            title: item.title,
            subtitle: (item.kind == .album ? "앨범 · " : "") + item.subtitleText,
            artwork: item.artworkSource,
            meta: DSTrackRowMeta(genre: item.genreIDs.first ?? "", rating: item.rating),
            showsMore: false
        )
    }
}

/// 스마트 폴더 타일.
struct FolderTile: View {
    let folder: FolderItem

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Image(systemName: DSIcon.folder.rawValue)
                .foregroundStyle(DSColor.accentTint.color)
            Text(folder.title)
                .dsTypography(DSTypography.titleMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .lineLimit(1)
            Text(folder.subtitle)
                .dsTypography(DSTypography.bodySm)
                .foregroundStyle(DSColor.textSecondary.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DSSpacing.md)
        .background(DSColor.surfaceRaised.color, in: RoundedRectangle(cornerRadius: DSRadius.lg))
    }
}

/// 폴더 타일 격자. 누르면 폴더 종류를 넘긴다.
struct FolderGrid: View {
    let folders: [FolderItem]
    let onTap: (FolderType) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.sm) {
            ForEach(folders) { folder in
                Button { onTap(folder.type) } label: { FolderTile(folder: folder) }
                    .buttonStyle(DSPressStyle(.subtle))
            }
        }
    }
}

/// 상태를 아직 받지 못했을 때.
struct LoadingScreen: View {
    var body: some View {
        DSLoadingIndicator()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}


/// 툴바 가운데 제목. 시스템 제목 대신 DS 글꼴(프리텐다드)로 그린다. `navigationTitle`은 VoiceOver용으로 같이 둔다.
struct ToolbarTitle: ToolbarContent {
    let title: String

    var body: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text(title)
                .dsTypography(DSTypography.titleMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .lineLimit(1)
        }
    }
}

/// 목록 행 공통 모양: 구분선과 배경 없이 위아래 4pt씩, 행 사이 8pt를 띄운다.
private struct PlainListRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: DSSpacing.xxs, leading: DSSpacing.md, bottom: DSSpacing.xxs, trailing: DSSpacing.md))
    }
}

extension View {
    /// `List` 행에 구분선 없는 공통 모양을 입힌다.
    func plainListRow() -> some View { modifier(PlainListRow()) }
}
