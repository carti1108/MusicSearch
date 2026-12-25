import MSDesignSystem
import SharedFeatureDiggingInterface
import SharedSearchDomain
import SwiftUI

/// 장르 지도에서 고른 세부장르의 발매를 앨범 커버로 넘긴다(MAP-002).
/// 처음에는 커버만 보이고, 가운데 커버를 누르면 제목·아티스트·수록곡이 나온다.
struct GenreCoverScreen: View {
    let releases: [DiggingRelease]
    let state: DiggingViewState
    let send: (DiggingViewAction) -> Void

    private static let coverSide: CGFloat = 300
    private static let revealDuration: TimeInterval = 0.25

    private var centered: DiggingRelease? {
        releases.first { $0.id == state.coverID }
    }

    private var covers: [Cover] {
        releases.enumerated().map { index, release in
            Cover(
                id: release.id,
                artworkURL: release.album.artworkURL,
                label: DiggingDisplay.coverLabel(release, position: index + 1, count: releases.count)
            )
        }
    }

    var body: some View {
        VStack(spacing: DSSpacing.md) {
            // 들추면 커버를 위로 올려 수록곡 자리를 넓힌다.
            if centered?.isExpanded != true { Spacer(minLength: 0) }
            CoverCarousel(
                items: covers,
                centeredID: Binding(get: { state.coverID }, set: { if let id = $0 { send(.coverCentered(id: id)) } }),
                cardSize: CGSize(width: Self.coverSide, height: Self.coverSide),
                card: { CoverCard(cover: $0) },
                onSelect: { send(.releaseTapped(id: $0)) }
            )
            .frame(height: Self.coverSide)
            if let centered, centered.isExpanded {
                revealed(centered)
                    .id(centered.id)
                    .transition(.opacity)
            } else {
                Text(DiggingDisplay.coverHint)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .transition(.opacity)
                Spacer(minLength: 0)
            }
        }
        .animation(.easeInOut(duration: Self.revealDuration), value: centered?.isExpanded)
        // 가운데 커버가 바뀔 때마다 짚는다. 처음 자리 잡을 때는 값이 바뀌지 않는다.
        .sensoryFeedback(.selection, trigger: state.coverID)
    }

    private func revealed(_ release: DiggingRelease) -> some View {
        VStack(spacing: DSSpacing.xs) {
            VStack(spacing: DSSpacing.xxs) {
                Text(release.album.title)
                    .dsTypography(DSTypography.titleMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                    .accessibilityAddTraits(.isHeader)
                Text(DiggingDisplay.releaseSubtitle(release.album))
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
            }
            .lineLimit(1)
            .padding(.horizontal, DSSpacing.md)
            List {
                DiggingReleaseTrackRows(release: release, state: state, send: send)
                    .plainListRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    /// 카드에 보이는 값만 담는다. 수록곡이나 미리듣기가 바뀔 때 카드를 다시 그리지 않는다.
    struct Cover: Identifiable, Equatable {
        let id: CatalogID
        let artworkURL: String?
        let label: String
    }

    private struct CoverCard: View {
        let cover: Cover

        var body: some View {
            DSArtwork(.remote(cover.artworkURL.flatMap(URL.init(string:))), size: .large(GenreCoverScreen.coverSide))
                .accessibilityElement()
                .accessibilityLabel(cover.label)
                .accessibilityAddTraits(.isButton)
        }
    }
}
