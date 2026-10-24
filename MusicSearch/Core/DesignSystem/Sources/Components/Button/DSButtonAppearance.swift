import SwiftUI

/// 버튼 종류·상태별 배경·글자색·최소 크기.
struct DSButtonAppearance: Equatable {
    enum Background: Equatable {
        case color(DSColorToken)
        case glass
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
            background = .color(DSColor.accentPrimary)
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
            content.dsSurface(.medium, cornerRadius: DSRadius.full)
        }
    }
}

/// 눌림 시 살짝 줄어드는 버튼 스타일 (기존 `BouncyButtonStyle` 대체).
public struct DSPressStyle: ButtonStyle {
    static let pressedScale: CGFloat = 0.96

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Self.pressedScale : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
