import SwiftUI

public enum DSRankBadgeKind: Sendable {
    /// 목록 행 안의 작은 숫자
    case list
    /// 포디움 카드에 겹치는 큰 숫자
    case podium
}

struct DSRankBadgeStyle: Equatable {
    let typography: DSTypographyToken
    let color: DSColorToken

    init(typography: DSTypographyToken, color: DSColorToken) {
        self.typography = typography
        self.color = color
    }

    init(rank: Int, kind: DSRankBadgeKind) {
        switch kind {
        case .list:
            self.init(typography: DSTypography.titleMd, color: DSColor.textPrimary)
        case .podium where rank == 1:
            self.init(typography: DSTypography.rankLg, color: DSColor.textPrimary)
        case .podium:
            self.init(typography: DSTypography.rankMd, color: DSColor.textSecondary)
        }
    }
}

/// 차트 순위 숫자.
public struct DSRankBadge: View {
    static let listWidth: CGFloat = 28

    private let rank: Int
    private let kind: DSRankBadgeKind

    public init(rank: Int, kind: DSRankBadgeKind) {
        self.rank = rank
        self.kind = kind
    }

    public var body: some View {
        let style = DSRankBadgeStyle(rank: rank, kind: kind)
        Text("\(rank)")
            .dsTypography(style.typography)
            .monospacedDigit()
            .foregroundStyle(style.color.color)
            .lineLimit(1)
            .frame(minWidth: kind == .list ? Self.listWidth : nil)
            .accessibilityLabel(Self.accessibilityLabel(rank: rank))
    }

    static func accessibilityLabel(rank: Int) -> String {
        "\(rank)위"
    }
}
