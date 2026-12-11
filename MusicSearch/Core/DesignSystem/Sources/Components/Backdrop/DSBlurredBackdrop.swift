import SwiftUI

public enum DSWeatherBackdrop: Sendable, CaseIterable {
    case clear
    case clouds
    case rain
    case thunderstorm
    case snow

    public var colors: (top: DSColorToken, bottom: DSColorToken) {
        switch self {
        case .clear: (DSColor.weatherClearTop, DSColor.weatherClearBottom)
        case .clouds: (DSColor.weatherCloudsTop, DSColor.weatherCloudsBottom)
        case .rain: (DSColor.weatherRainTop, DSColor.weatherRainBottom)
        case .thunderstorm: (DSColor.weatherThunderstormTop, DSColor.weatherThunderstormBottom)
        case .snow: (DSColor.weatherSnowTop, DSColor.weatherSnowBottom)
        }
    }
}

public enum DSBackdropSource: Sendable, Equatable {
    /// 대표 곡 아트를 흐리게 (차트 1위, 디깅 시드)
    case artwork(DSArtworkSource)
    case weather(DSWeatherBackdrop)
    case dark
}

enum DSBackdropRendering: Equatable {
    case blurredArtwork(DSArtworkSource)
    case gradient(top: DSColorToken, bottom: DSColorToken)
    case dark
    case solid

    init(source: DSBackdropSource, reduceTransparency: Bool) {
        guard !reduceTransparency else {
            self = .solid
            return
        }
        switch source {
        case .artwork(let artwork):
            self = .blurredArtwork(artwork)
        case .weather(let weather):
            self = .gradient(top: weather.colors.top, bottom: weather.colors.bottom)
        case .dark:
            self = .dark
        }
    }
}

/// 흐린 커버 위에 덮는 막.
public enum DSBackdropStyle: Sendable {
    /// 바탕색 막 65%. 커버를 가운데 잘라 채운다.
    case standard
    /// 커버 전체를 화면에 늘려 채우고, iOS 26부터는 clear 글래스, 그 아래는 바탕색 막 35%를 덮는다.
    case glass
}

enum DSBackdropVeil: Equatable {
    case overlay(opacity: Double)
    case clearGlass

    static let lightOverlayOpacity = 0.35

    init(style: DSBackdropStyle, isGlassAvailable: Bool) {
        switch style {
        case .standard: self = .overlay(opacity: DSBlurredBackdrop.overlayOpacity)
        case .glass: self = isGlassAvailable ? .clearGlass : .overlay(opacity: Self.lightOverlayOpacity)
        }
    }
}

/// 화면 전체 배경. 투명도 줄이기가 켜져 있으면 단색이다.
public struct DSBlurredBackdrop: View {
    public static let artworkBlurRadius: CGFloat = 40
    /// 바탕색 막. 밝은 커버(다크)·어두운 커버(라이트)에서도 바로 위 글자가 읽히게 바탕 쪽으로 충분히 기울인다.
    public static let overlayOpacity: Double = 0.65

    private let source: DSBackdropSource
    private let style: DSBackdropStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init(_ source: DSBackdropSource, style: DSBackdropStyle = .standard) {
        self.source = source
        self.style = style
    }

    private static var isGlassAvailable: Bool {
        if #available(iOS 26.0, *) { true } else { false }
    }

    public var body: some View {
        content
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch DSBackdropRendering(source: source, reduceTransparency: reduceTransparency) {
        case .blurredArtwork(let artwork):
            GeometryReader { proxy in
                blurredArtwork(artwork, in: proxy.size)
                    .overlay { veil }
            }
        case .gradient(let top, let bottom):
            LinearGradient(colors: [top.color, bottom.color], startPoint: .top, endPoint: .bottom)
        case .dark, .solid:
            DSColor.backgroundBase.color
        }
    }

    @ViewBuilder
    private func blurredArtwork(_ artwork: DSArtworkSource, in size: CGSize) -> some View {
        switch style {
        case .standard:
            DSArtwork(artwork, size: .large(max(size.width, size.height)))
                .frame(width: size.width, height: size.height)
                .clipped()
                .blur(radius: Self.artworkBlurRadius, opaque: true)
        case .glass:
            // 정사각 커버를 화면 비율로 세로로 늘린다. 가운데만 잘라 크게 확대하지 않는다.
            DSArtwork(artwork, size: .large(size.width))
                .scaleEffect(x: 1, y: size.height / max(size.width, 1), anchor: .top)
                .frame(width: size.width, height: size.height, alignment: .top)
                .clipped()
                .blur(radius: Self.artworkBlurRadius, opaque: true)
        }
    }

    @ViewBuilder
    private var veil: some View {
        switch DSBackdropVeil(style: style, isGlassAvailable: Self.isGlassAvailable) {
        case .overlay(let opacity):
            DSColor.backgroundBase.color.opacity(opacity)
        case .clearGlass:
            if #available(iOS 26.0, *) {
                Color.clear.glassEffect(.clear, in: Rectangle())
            }
        }
    }
}
