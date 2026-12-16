import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureStatsInterface
import SwiftUI

/// ④ 통계 탭(ARC-024). 요약 줄, 1위 카드, 2위부터 순위 목록.
public struct StatsScreenView: View {
    let model: ScreenModel<StatsViewState, StatsViewAction>
    @State private var artistTapCount = 0

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: StatsDisplay.title) { EmptyView() }
            switch model.state {
            case .ranked(let summary):
                RankedStats(display: StatsDisplay(summary: summary)) {
                    artistTapCount += 1
                    model.send(.artistTapped(key: $0))
                }
            case .empty:
                DSEmptyState(
                    icon: .chart,
                    title: StatsDisplay.emptyTitle,
                    message: StatsDisplay.emptyMessage,
                    actionTitle: StatsDisplay.goToArchiveTitle
                ) { model.send(.goToArchiveTapped) }
                .frame(maxHeight: .infinity)
            case .loading, nil:
                LoadingScreen()
            }
        }
        .background { backdrop }
        .sensoryFeedback(.impact(weight: .light), trigger: artistTapCount)
        .onAppear { model.send(.appeared) }
    }

    /// 1위의 가장 최근 기록 커버를 흐리게 깐다. 빈 화면·불러오는 중은 기본 배경.
    @ViewBuilder
    private var backdrop: some View {
        if case .ranked(let summary) = model.state, let top = summary.artists.first {
            DSBlurredBackdrop(.artwork(top.latestItem.artworkSource), style: .glass)
        } else {
            DSColor.backgroundBase.color.ignoresSafeArea()
        }
    }
}

private struct RankedStats: View {
    let display: StatsDisplay
    let onTap: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                SummaryStrip(metrics: display.metrics)
                Text(StatsDisplay.sectionTitle)
                    .dsTypography(DSTypography.titleMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                Button { onTap(display.hero.artist.key) } label: { HeroCard(hero: display.hero) }
                    .buttonStyle(DSPressStyle(.subtle))
                if !display.rows.isEmpty {
                    Text(StatsDisplay.listTitle)
                        .dsTypography(DSTypography.labelMd)
                        .foregroundStyle(DSColor.textSecondary.color)
                    VStack(spacing: DSSpacing.xs) {
                        ForEach(display.rows) { row in
                            Button { onTap(row.artist.key) } label: { RankRow(row: row) }
                                .buttonStyle(DSPressStyle(.highlight))
                        }
                    }
                }
            }
            .padding(DSSpacing.md)
        }
    }
}

/// 1px 선으로 나눈 요약 세 칸.
private struct SummaryStrip: View {
    let metrics: [StatsDisplay.Metric]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(metrics.enumerated()), id: \.offset) { index, metric in
                if index > 0 {
                    Rectangle().fill(DSColor.borderSubtle.color).frame(width: 1)
                }
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(metric.label)
                        .dsTypography(DSTypography.labelSm)
                        .foregroundStyle(DSColor.textSecondary.color)
                    Text(metric.value)
                        .dsTypography(DSTypography.titleMd)
                        .foregroundStyle(DSColor.textPrimary.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, DSSpacing.sm)
            }
        }
        .padding(.vertical, DSSpacing.sm)
        .overlay(RoundedRectangle(cornerRadius: DSRadius.md).stroke(DSColor.borderSubtle.color, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

private struct HeroCard: View {
    let hero: StatsDisplay.Hero

    var body: some View {
        HStack(alignment: .bottom, spacing: DSSpacing.md) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text(hero.rankText)
                    .dsTypography(DSTypography.rankMd)
                    .foregroundStyle(DSColor.accentTint.color)
                Text(hero.artist.displayName)
                    .dsTypography(DSTypography.headlineMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                    .lineLimit(2)
                Text(hero.captionText)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                Text(StatsDisplay.showRecordsTitle)
                    .dsTypography(DSTypography.labelSm)
                    .foregroundStyle(DSColor.accentTint.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            DSArtwork(hero.artist.latestItem.artworkSource, size: .large(Self.artworkSide))
        }
        .padding(DSSpacing.md)
        .background(DSColor.surfaceRaised.color, in: RoundedRectangle(cornerRadius: DSRadius.lg))
        .accessibilityElement(children: .combine)
    }

    private static let artworkSide: CGFloat = 96
}

private struct RankRow: View {
    let row: StatsDisplay.Row

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            Text(row.rankText)
                .dsTypography(DSTypography.monoSm)
                .foregroundStyle(DSColor.textSecondary.color)
                .frame(width: Self.rankWidth, alignment: .leading)
            DSArtwork(row.artist.latestItem.artworkSource, size: .compact)
            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text(row.artist.displayName)
                    .dsTypography(DSTypography.titleMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                    .lineLimit(1)
                RatioBar(ratio: row.ratio)
            }
            Text(row.countText)
                .dsTypography(DSTypography.labelMd)
                .foregroundStyle(DSColor.textSecondary.color)
        }
        .padding(.vertical, DSSpacing.xxs)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private static let rankWidth: CGFloat = 20
}

/// 1위 대비 비율 막대.
private struct RatioBar: View {
    let ratio: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(DSColor.borderSubtle.color)
                Capsule().fill(DSColor.accentTint.color).frame(width: proxy.size.width * ratio)
            }
        }
        .frame(height: Self.height)
        .accessibilityHidden(true)
    }

    private static let height: CGFloat = 4
}
