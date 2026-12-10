import MSDesignSystem
import SharedFeatureGenreMapInterface
import SwiftUI

/// 세부장르를 누르면 뜨는 하단 시트(MAP-001). 내 영역은 대표작·최근 메모·아카이브 보기,
/// 미개척·원거리는 인접 근거와 크레이트 진입.
struct GenreMapSheetView: View {
    let sheet: GenreMapSheet
    let send: (GenreMapViewAction) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                switch sheet {
                case .mine(let mine): mineContent(mine)
                case .unexplored(let unexplored): unexploredContent(unexplored)
                }
            }
            .padding(DSSpacing.lg)
        }
        .tint(DSColor.accentTint.color)
    }

    @ViewBuilder
    private func mineContent(_ mine: MineGenreSheet) -> some View {
        title(mine.displayName, caption: mine.captionText)
        if let representative = mine.representative {
            section("대표작") { ArchiveItemRow(item: representative) }
        }
        if let memo = mine.recentMemo {
            section("최근 메모") {
                Text(memo)
                    .dsTypography(DSTypography.bodyMd)
                    .foregroundStyle(DSColor.textPrimary.color)
            }
        }
        DSButton("아카이브에서 보기") { send(.archiveFilterTapped) }
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func unexploredContent(_ unexplored: UnexploredGenreSheet) -> some View {
        title(unexplored.displayName, caption: unexplored.captionText)
        if !unexplored.connectedGenreNames.isEmpty {
            section("연결된 내 장르") { chips(unexplored.connectedGenreNames) }
        }
        if !unexplored.sharedLineageNames.isEmpty {
            section("공유 계보") { chips(unexplored.sharedLineageNames) }
        }
        DSButton("크레이트 열기") { send(.crateTapped) }
            .frame(maxWidth: .infinity)
    }

    private func title(_ name: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(name)
                .dsTypography(DSTypography.headlineMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .accessibilityAddTraits(.isHeader)
            Text(caption)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textSecondary.color)
        }
    }

    private func section(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(label)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textSecondary.color)
            content()
        }
    }

    private func chips(_ names: [String]) -> some View {
        HStack(spacing: DSSpacing.xs) {
            ForEach(names, id: \.self) { DSChip($0, kind: .tag) }
        }
    }
}
