import SwiftUI

/// 차트 1~3위 자리. 값은 앱 `PodiumCell`과 같다.
public enum DSPodiumPlace: Int, Sendable, CaseIterable {
    case first = 1
    case second
    case third

    public var cardWidth: CGFloat {
        self == .first ? 124 : 104
    }

    public var artworkSide: CGFloat {
        self == .first ? 96 : 72
    }

    public var nameTypography: DSTypographyToken {
        self == .first ? DSTypography.titleMd : DSTypography.labelMd
    }

    /// 포디움을 배치하는 쪽이 적용하는 크기 배율.
    public var layoutScale: CGFloat {
        self == .first ? 1.05 : 0.85
    }

    /// 포디움을 배치하는 쪽이 적용하는 세로 이동.
    public var verticalOffset: CGFloat {
        self == .first ? -14 : 18
    }

    var numeralOffset: CGSize {
        CGSize(width: -8, height: self == .first ? -18 : -12)
    }
}

/// 차트 포디움 카드. 순위 숫자가 카드 왼쪽 위 밖으로 겹친다.
public struct DSPodiumCard: View {
    static let nameLineLimit = 2

    private let place: DSPodiumPlace
    private let name: String
    private let artwork: DSArtworkSource
    private let trend: DSTrend

    public init(place: DSPodiumPlace, name: String, artwork: DSArtworkSource, trend: DSTrend) {
        self.place = place
        self.name = name
        self.artwork = artwork
        self.trend = trend
    }

    public var body: some View {
        VStack(spacing: DSSpacing.xs) {
            DSArtwork(artwork, size: .large(place.artworkSide))
            Text(name)
                .dsTypography(place.nameTypography)
                .foregroundStyle(DSColor.textPrimary.color)
                .multilineTextAlignment(.center)
                .lineLimit(Self.nameLineLimit)
                .frame(maxWidth: .infinity)
            DSTrendIndicator(trend)
        }
        .padding(DSSpacing.sm)
        .frame(width: place.cardWidth)
        .dsSurface(.weak, cornerRadius: DSRadius.xl)
        .overlay(alignment: .topLeading) {
            DSRankBadge(rank: place.rawValue, kind: .podium)
                .offset(place.numeralOffset)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.accessibilityText(place: place, name: name, trend: trend))
    }

    static func accessibilityText(place: DSPodiumPlace, name: String, trend: DSTrend) -> String {
        [DSRankBadge.accessibilityLabel(rank: place.rawValue), name, trend.accessibilityText]
            .joined(separator: ", ")
    }
}
