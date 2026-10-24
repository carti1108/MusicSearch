import SwiftUI

public enum DSTrackRowSize: Sendable {
    /// 차트 순위 행
    case compact
    /// 검색·보관함 행
    case regular

    var artworkSize: DSArtworkSize {
        switch self {
        case .compact: .compact
        case .regular: .regular
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .compact: DSSpacing.xs
        case .regular: DSSpacing.sm
        }
    }
}

public struct DSTrackRowMeta: Sendable, Equatable {
    public let genre: String
    public let rating: Double?

    public init(genre: String, rating: Double?) {
        self.genre = genre
        self.rating = rating
    }
}

enum DSTrackRowTrailing: Equatable {
    case none
    case more
    case equalizer
    case bookmark

    init(state: DSTrackPlaybackState, showsMore: Bool) {
        switch state {
        case .playing: self = .equalizer
        case .saved: self = .bookmark
        case .default: self = showsMore ? .more : .none
        }
    }
}

/// 트랙 한 줄. 차트(순위+등락)·보관함(meta)·검색(trailing) 행을 속성 조합으로 표현한다.
public struct DSTrackRow: View {
    static let titleSpacing: CGFloat = 2
    static let metaSpacing: CGFloat = 6
    static let ratingSpacing: CGFloat = 2
    static let ratingIconSide: CGFloat = 10
    static let trailingIconSide: CGFloat = 18

    private let title: String
    private let subtitle: String
    private let artwork: DSArtworkSource
    private let size: DSTrackRowSize
    private let state: DSTrackPlaybackState
    private let rank: Int?
    private let trend: DSTrend?
    private let meta: DSTrackRowMeta?
    private let showsMore: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(
        title: String,
        subtitle: String,
        artwork: DSArtworkSource,
        size: DSTrackRowSize = .regular,
        state: DSTrackPlaybackState = .default,
        rank: Int? = nil,
        trend: DSTrend? = nil,
        meta: DSTrackRowMeta? = nil,
        showsMore: Bool = true
    ) {
        self.title = title
        self.subtitle = subtitle
        self.artwork = artwork
        self.size = size
        self.state = state
        self.rank = rank
        self.trend = trend
        self.meta = meta
        self.showsMore = showsMore
    }

    public var body: some View {
        HStack(spacing: DSSpacing.sm) {
            if let rank {
                DSRankBadge(rank: rank, kind: .list)
            }
            DSArtwork(artwork, size: size.artworkSize)
            titles
            if let meta {
                metaView(meta)
            }
            if let trend {
                DSTrendIndicator(trend)
            }
            trailingView
        }
        .padding(.horizontal, DSSpacing.sm)
        .padding(.vertical, size.verticalPadding)
        .dsSurface(Self.surfaceStrength(for: state), cornerRadius: DSRadius.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            Self.accessibilityText(title: title, subtitle: subtitle, rank: rank, trend: trend, meta: meta, state: state)
        )
    }

    private var titles: some View {
        let lineLimit = Self.titleLineLimit(isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)
        return VStack(alignment: .leading, spacing: Self.titleSpacing) {
            Text(title)
                .dsTypography(DSTypography.titleMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .lineLimit(lineLimit)
            Text(subtitle)
                .dsTypography(DSTypography.bodySm)
                .foregroundStyle(DSColor.textSecondary.color)
                .lineLimit(lineLimit)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metaView(_ meta: DSTrackRowMeta) -> some View {
        VStack(alignment: .trailing, spacing: Self.metaSpacing) {
            DSChip(meta.genre, kind: .tag)
            if let rating = meta.rating {
                HStack(spacing: Self.ratingSpacing) {
                    DSIcon.star.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: Self.ratingIconSide, height: Self.ratingIconSide)
                    Text(Self.formattedRating(rating))
                        .dsTypography(DSTypography.labelSm)
                }
                .foregroundStyle(DSColor.textSecondary.color)
            }
        }
    }

    @ViewBuilder
    private var trailingView: some View {
        switch DSTrackRowTrailing(state: state, showsMore: showsMore) {
        case .none:
            EmptyView()
        case .equalizer:
            PlaybackEqualizer()
        case .more:
            trailingIcon(.more)
        case .bookmark:
            trailingIcon(.bookmark)
        }
    }

    private func trailingIcon(_ icon: DSIcon) -> some View {
        icon.image
            .resizable()
            .scaledToFit()
            .frame(width: Self.trailingIconSide, height: Self.trailingIconSide)
            .foregroundStyle(DSColor.textSecondary.color)
    }

    static func surfaceStrength(for state: DSTrackPlaybackState) -> DSSurfaceStrength {
        state == .playing ? .medium : .weak
    }

    static func formattedRating(_ rating: Double) -> String {
        String(format: "%.1f", rating)
    }

    /// 접근성 글자 크기에서는 제목·부제를 2줄까지 보여 준다.
    static func titleLineLimit(isAccessibilitySize: Bool) -> Int {
        isAccessibilitySize ? 2 : 1
    }

    static func accessibilityText(
        title: String,
        subtitle: String,
        rank: Int?,
        trend: DSTrend?,
        meta: DSTrackRowMeta?,
        state: DSTrackPlaybackState
    ) -> String {
        let parts: [String?] = [
            rank.map(DSRankBadge.accessibilityLabel(rank:)),
            title,
            subtitle,
            meta.map { "장르 \($0.genre)" },
            meta?.rating.map { "평점 \(formattedRating($0))" },
            trend?.accessibilityText,
            state.accessibilityText,
        ]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }
}
