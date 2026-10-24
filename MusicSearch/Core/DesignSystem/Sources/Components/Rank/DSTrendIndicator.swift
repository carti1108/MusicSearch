import SwiftUI

/// 순위 등락 표시 (▲/▼/–). Figma에서 폭 32로 고정되어 가운데 정렬된다.
public struct DSTrendIndicator: View {
    public static let width: CGFloat = 32
    static let minimumScaleFactor: CGFloat = 0.5

    private let trend: DSTrend

    public init(_ trend: DSTrend) {
        self.trend = trend
    }

    public var body: some View {
        Text(trend.symbolText)
            .dsTypography(DSTypography.labelSm)
            .foregroundStyle(trend.color.color)
            .lineLimit(1)
            .minimumScaleFactor(Self.minimumScaleFactor)
            .frame(width: Self.width)
            .accessibilityLabel(trend.accessibilityText)
    }
}
