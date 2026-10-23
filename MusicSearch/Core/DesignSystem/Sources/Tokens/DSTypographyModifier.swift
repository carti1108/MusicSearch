import SwiftUI

struct DSTypographyModifier: ViewModifier {
    let token: DSTypographyToken
    @ScaledMetric private var scaledSize: CGFloat

    init(token: DSTypographyToken) {
        self.token = token
        self._scaledSize = ScaledMetric(wrappedValue: token.size, relativeTo: token.textStyle.fontTextStyle)
    }

    func body(content: Content) -> some View {
        let font = token.baseFont(ofSize: scaledSize)
        content
            .font(Font(font))
            .lineSpacing(token.lineSpacing(for: font))
            .tracking(token.letterSpacing * (scaledSize / token.size))
    }
}

extension DSTypographyToken.TextStyle {
    var fontTextStyle: Font.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title2: .title2
        case .headline: .headline
        case .body: .body
        case .callout: .callout
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption1: .caption
        case .caption2: .caption2
        }
    }
}

@MainActor
public extension View {
    func dsTypography(_ token: DSTypographyToken) -> some View {
        modifier(DSTypographyModifier(token: token))
    }
}
