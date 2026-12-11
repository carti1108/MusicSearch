import SwiftUI

/// 버튼 종류·상태별 배경·글자색·최소 크기.
struct DSButtonAppearance: Equatable {
    enum Background: Equatable {
        case color(DSColorToken)
        case glass
        /// 색이 비치는 반응형 글래스. 화면의 대표 동작 하나에만 쓴다(HIG: 색 강조는 아껴 쓴다).
        case tintedGlass(DSColorToken)
    }

    static let floatingSide: CGFloat = 56

    let background: Background
    let foreground: DSColorToken
    let minSide: CGFloat

    init(kind: DSButtonKind, isEnabled: Bool) {
        minSide = DSSize.touchTarget
        guard isEnabled else {
            background = .color(DSColor.surfaceOverlay)
            foreground = DSColor.textDisabled
            return
        }
        switch kind {
        case .primary:
            background = .color(DSColor.accentPrimary)
            foreground = DSColor.textOnAccent
        case .secondary:
            background = .glass
            foreground = DSColor.textPrimary
        case .destructive:
            background = .color(DSColor.statusError)
            foreground = DSColor.textPrimary
        }
    }

    init(iconKind: DSIconButtonKind) {
        switch iconKind {
        case .glass:
            background = .glass
            foreground = DSColor.textPrimary
            minSide = DSSize.touchTarget
        case .floating:
            background = .tintedGlass(DSColor.accentPrimary)
            foreground = DSColor.textOnAccent
            minSide = Self.floatingSide
        }
    }
}

struct DSButtonBackground: ViewModifier {
    let background: DSButtonAppearance.Background

    func body(content: Content) -> some View {
        switch background {
        case .color(let token):
            content.background(token.color, in: Capsule())
        case .glass:
            // iOS 26부터 Liquid Glass. 그 아래는 머티리얼 블러로 대신한다.
            if #available(iOS 26.0, *) {
                content.glassEffect(.regular.interactive(), in: Capsule())
            } else {
                content.dsSurface(.medium, cornerRadius: DSRadius.full)
            }
        case .tintedGlass(let token):
            if #available(iOS 26.0, *) {
                content.glassEffect(.regular.tint(token.color).interactive(), in: Capsule())
            } else {
                content.background(token.color, in: Capsule())
            }
        }
    }
}

/// 떠 있는 패널(토스트, 재생 패널)용 둥근 사각 글래스. iOS 26 미만은 머티리얼로 대신한다.
struct DSGlassPanel: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
    }
}

extension View {
    /// 콘텐츠 위에 떠 있는 패널의 글래스 배경. 패널 안 버튼에는 글래스를 겹치지 않는다(HIG).
    public func dsGlassPanel(cornerRadius: CGFloat = DSRadius.xl) -> some View {
        modifier(DSGlassPanel(cornerRadius: cornerRadius))
    }

    /// DS 글래스 버튼과 같은 배경. `DSIconButton`으로 못 만드는 컨트롤(메뉴 라벨 등)에 쓴다.
    public func dsGlassBackground() -> some View {
        modifier(DSButtonBackground(background: .glass))
    }
}

/// 눌렀을 때 주는 반응. HIG: 눌린 것을 바로 보이게 하고, 동작 줄이기가 켜지면 크기 변화 대신 흐림으로 알린다.
public enum DSPressEffect: Equatable, Sendable {
    /// 칩·아이콘처럼 작은 조작: 글래스 버튼처럼 커진다.
    case grow
    /// 그리드 셀·폴더 타일처럼 큰 덩어리: 조금만 커진다.
    case subtle
    /// 목록 행: 시스템 목록처럼 배경을 강조한다.
    case highlight
    /// 반응을 시스템(반응형 글래스)에 맡긴다.
    case none

    /// 글래스 배경은 iOS 26 반응형 글래스가 스스로 반응하므로 겹치지 않게 비운다.
    static func forButton(background: DSButtonAppearance.Background, supportsInteractiveGlass: Bool) -> Self {
        switch background {
        case .glass, .tintedGlass: supportsInteractiveGlass ? .none : .grow
        case .color: .grow
        }
    }

    static var supportsInteractiveGlass: Bool {
        if #available(iOS 26.0, *) { true } else { false }
    }
}

/// 눌림 상태에서 그릴 값.
struct DSPressFeedback: Equatable {
    static let identity = Self(scale: 1, opacity: 1, isHighlighted: false)
    static let growScale = 1.08
    static let subtleScale = 1.03
    static let reducedMotionOpacity = 0.7

    let scale: Double
    let opacity: Double
    let isHighlighted: Bool

    init(scale: Double, opacity: Double, isHighlighted: Bool) {
        self.scale = scale
        self.opacity = opacity
        self.isHighlighted = isHighlighted
    }

    init(effect: DSPressEffect, isPressed: Bool, reduceMotion: Bool) {
        guard isPressed else {
            self = .identity
            return
        }
        switch effect {
        case .grow, .subtle:
            self = reduceMotion
                ? Self(scale: 1, opacity: Self.reducedMotionOpacity, isHighlighted: false)
                : Self(scale: effect == .grow ? Self.growScale : Self.subtleScale, opacity: 1, isHighlighted: false)
        case .highlight:
            self = Self(scale: 1, opacity: 1, isHighlighted: true)
        case .none:
            self = .identity
        }
    }
}

/// 눌림 반응 버튼 스타일. 앱의 모든 커스텀 버튼은 `.plain` 대신 이것을 쓴다.
public struct DSPressStyle: ButtonStyle {
    private static let highlightInset: CGFloat = -DSSpacing.xxs
    let effect: DSPressEffect

    public init(_ effect: DSPressEffect = .grow) {
        self.effect = effect
    }

    public func makeBody(configuration: Configuration) -> some View {
        PressBody(configuration: configuration, effect: effect)
    }

    private struct PressBody: View {
        let configuration: Configuration
        let effect: DSPressEffect
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            let feedback = DSPressFeedback(effect: effect, isPressed: configuration.isPressed, reduceMotion: reduceMotion)
            configuration.label
                .background {
                    RoundedRectangle(cornerRadius: DSRadius.md, style: .continuous)
                        .fill(DSColor.surfaceRaised.color)
                        .padding(DSPressStyle.highlightInset)
                        .opacity(feedback.isHighlighted ? 1 : 0)
                }
                .scaleEffect(feedback.scale)
                .opacity(feedback.opacity)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
        }
    }
}
