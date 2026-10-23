import UIKit

/// 디자인 토큰 글자 스타일. `textStyle`을 기준으로 Dynamic Type에 맞춰 커진다.
public struct DSTypographyToken: Sendable, Hashable {
    public enum Family: Sendable, Hashable {
        case system
        case monospaced
    }

    public enum TextStyle: Sendable, Hashable {
        case largeTitle
        case title2
        case headline
        case body
        case callout
        case subheadline
        case footnote
        case caption1
        case caption2
    }

    public let family: Family
    public let size: CGFloat
    public let lineHeight: CGFloat
    /// CSS 굵기 값(100...900)
    public let weight: Int
    public let letterSpacing: CGFloat
    public let textStyle: TextStyle

    public init(family: Family, size: CGFloat, lineHeight: CGFloat, weight: Int, letterSpacing: CGFloat, textStyle: TextStyle) {
        self.family = family
        self.size = size
        self.lineHeight = lineHeight
        self.weight = weight
        self.letterSpacing = letterSpacing
        self.textStyle = textStyle
    }

    public func uiFont(compatibleWith traits: UITraitCollection?) -> UIFont {
        UIFontMetrics(forTextStyle: textStyle.uiTextStyle)
            .scaledFont(for: baseFont(ofSize: size), compatibleWith: traits)
    }

    /// `font`가 토큰 크기에서 커진 비율만큼 줄 높이를 키웠을 때 필요한 줄 간격.
    public func lineSpacing(for font: UIFont) -> CGFloat {
        max(0, lineHeight * (font.pointSize / size) - font.lineHeight)
    }

    func baseFont(ofSize pointSize: CGFloat) -> UIFont {
        switch family {
        case .system:
            UIFont.systemFont(ofSize: pointSize, weight: uiWeight)
        case .monospaced:
            UIFont.monospacedSystemFont(ofSize: pointSize, weight: uiWeight)
        }
    }

    private var uiWeight: UIFont.Weight {
        switch weight {
        case ...100: .ultraLight
        case ...200: .thin
        case ...300: .light
        case ...400: .regular
        case ...500: .medium
        case ...600: .semibold
        case ...700: .bold
        case ...800: .heavy
        default: .black
        }
    }
}

extension DSTypographyToken.TextStyle {
    var uiTextStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title2: .title2
        case .headline: .headline
        case .body: .body
        case .callout: .callout
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption1: .caption1
        case .caption2: .caption2
        }
    }
}
