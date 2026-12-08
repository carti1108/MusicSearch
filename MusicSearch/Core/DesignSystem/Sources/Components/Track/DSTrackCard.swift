import SwiftUI

public enum DSTrackCardLayout: Sendable {
    /// 아트 위에 제목을 겹친다 (디깅)
    case overlay
    /// 아트 아래에 제목을 둔다 (날씨 캐러셀)
    case caption
}

public enum DSTrackCardSize: Sendable {
    case medium
    case large
}

/// 앨범아트가 주인공인 트랙 카드.
public struct DSTrackCard: View {
    static let scrimHeightRatio: CGFloat = 0.55
    static let scrimMaxOpacity: Double = 0.75
    static let overlayInset: CGFloat = 14
    static let overlayStateIconSide: CGFloat = 18
    static let captionStateIconSide: CGFloat = 14
    static let captionTitleSpacing: CGFloat = 2

    private let title: String
    private let subtitle: String
    private let artwork: DSArtworkSource
    private let layout: DSTrackCardLayout
    private let size: DSTrackCardSize
    private let state: DSTrackPlaybackState
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(
        title: String,
        subtitle: String,
        artwork: DSArtworkSource,
        layout: DSTrackCardLayout,
        size: DSTrackCardSize = .large,
        state: DSTrackPlaybackState = .default
    ) {
        self.title = title
        self.subtitle = subtitle
        self.artwork = artwork
        self.layout = layout
        self.size = size
        self.state = state
    }

    public var body: some View {
        Group {
            switch layout {
            case .overlay: overlayCard
            case .caption: captionCard
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            DSTrackRow.accessibilityText(title: title, subtitle: subtitle, rank: nil, trend: nil, meta: nil, state: state)
        )
    }

    /// overlay는 카드 전체 크기, caption은 아트 크기.
    public static func frameSize(layout: DSTrackCardLayout, size: DSTrackCardSize) -> CGSize {
        switch (layout, size) {
        case (.overlay, .medium): CGSize(width: 220, height: 260)
        case (.overlay, .large): CGSize(width: 300, height: 250)
        case (.caption, .medium): CGSize(width: 140, height: 140)
        case (.caption, .large): CGSize(width: 200, height: 200)
        }
    }

    private var titleTypography: DSTypographyToken {
        size == .large ? DSTypography.headlineMd : DSTypography.titleMd
    }

    private var lineLimit: Int {
        DSTrackRow.titleLineLimit(isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)
    }

    private var overlayCard: some View {
        let frame = Self.frameSize(layout: .overlay, size: size)
        return ZStack(alignment: .bottomLeading) {
            DSArtwork(artwork, size: .large(max(frame.width, frame.height)))
                .frame(width: frame.width, height: frame.height)
                .clipped()
            scrim(height: frame.height * Self.scrimHeightRatio)
            VStack(alignment: .leading) {
                Text(title)
                    .dsTypography(titleTypography)
                    .foregroundStyle(DSColor.textPrimary.color)
                Text(subtitle)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
            }
            .lineLimit(lineLimit)
            .padding(Self.overlayInset)
        }
        // 아트 위 글자는 모드와 상관없이 어두운 그라데이션 + 밝은 글자.
        .environment(\.colorScheme, .dark)
        .frame(width: frame.width, height: frame.height)
        .overlay(alignment: .topTrailing) {
            stateBadge(iconSide: Self.overlayStateIconSide, iconColor: DSColor.textPrimary)
                .padding(Self.overlayInset)
        }
        .dsSurface(.weak, cornerRadius: DSRadius.xl)
        // 배경과 커버 밝기가 비슷해도 카드 가장자리가 보이게.
        .shadow(color: DSColor.cardShadow.color, radius: DSEffect.cardShadowRadius, x: 0, y: DSEffect.cardShadowY)
    }

    private func scrim(height: CGFloat) -> some View {
        LinearGradient(
            colors: [
                DSColor.backgroundBase.color.opacity(0),
                DSColor.backgroundBase.color.opacity(Self.scrimMaxOpacity),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: height)
    }

    private var captionCard: some View {
        let side = Self.frameSize(layout: .caption, size: size).width
        return VStack(spacing: DSSpacing.sm) {
            DSArtwork(artwork, size: .large(side))
                .shadow(color: DSColor.cardShadow.color, radius: DSEffect.cardShadowRadius, x: 0, y: DSEffect.cardShadowY)
            VStack(spacing: Self.captionTitleSpacing) {
                Text(title)
                    .dsTypography(titleTypography)
                    .foregroundStyle(DSColor.textPrimary.color)
                Text(subtitle)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                stateBadge(iconSide: Self.captionStateIconSide, iconColor: DSColor.textSecondary)
            }
            .lineLimit(lineLimit)
            .multilineTextAlignment(.center)
        }
        .frame(width: side)
    }

    @ViewBuilder
    private func stateBadge(iconSide: CGFloat, iconColor: DSColorToken) -> some View {
        switch state {
        case .default:
            EmptyView()
        case .playing:
            PlaybackEqualizer()
        case .saved:
            DSIcon.bookmark.image
                .resizable()
                .scaledToFit()
                .frame(width: iconSide, height: iconSide)
                .foregroundStyle(iconColor.color)
        }
    }
}
