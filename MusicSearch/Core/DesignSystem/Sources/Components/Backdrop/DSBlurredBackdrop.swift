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

/// 화면 전체 배경. 투명도 줄이기가 켜져 있으면 단색이다.
public struct DSBlurredBackdrop: View {
    public static let artworkBlurRadius: CGFloat = 40
    /// 바탕색 막. 밝은 커버(다크)·어두운 커버(라이트)에서도 바로 위 글자가 읽히게 바탕 쪽으로 충분히 기울인다.
    public static let overlayOpacity: Double = 0.65

    private let source: DSBackdropSource
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init(_ source: DSBackdropSource) {
        self.source = source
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
                DSArtwork(artwork, size: .large(max(proxy.size.width, proxy.size.height)))
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .blur(radius: Self.artworkBlurRadius, opaque: true)
                    .overlay(DSColor.backgroundBase.color.opacity(Self.overlayOpacity))
            }
        case .gradient(let top, let bottom):
            LinearGradient(colors: [top.color, bottom.color], startPoint: .top, endPoint: .bottom)
        case .dark, .solid:
            DSColor.backgroundBase.color
        }
    }
}
