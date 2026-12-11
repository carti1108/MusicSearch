import SwiftUI

public enum DSIconButtonKind: Sendable {
    /// Liquid Glass 원형 44pt (iOS 26 미만은 머티리얼 블러)
    case glass
    /// 흰 원형 56pt + 그림자
    case floating
}

/// 아이콘 하나짜리 원형 버튼. 접근성 라벨이 필수다.
public struct DSIconButton: View {
    static let glassIconSide: CGFloat = 20
    static let floatingIconSide: CGFloat = 28

    private let icon: DSIcon
    private let kind: DSIconButtonKind
    private let accessibilityLabel: String
    private let action: () -> Void

    public init(_ icon: DSIcon, kind: DSIconButtonKind = .glass, accessibilityLabel: String, action: @escaping () -> Void) {
        self.icon = icon
        self.kind = kind
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        let appearance = DSButtonAppearance(iconKind: kind)
        let iconSide = kind == .floating ? Self.floatingIconSide : Self.glassIconSide
        Button(action: action) {
            icon.image
                .resizable()
                .scaledToFit()
                .frame(width: iconSide, height: iconSide)
                .foregroundStyle(appearance.foreground.color)
                .frame(width: appearance.minSide, height: appearance.minSide)
                .modifier(DSButtonBackground(background: appearance.background))
                .shadow(
                    color: kind == .floating ? DSColor.cardShadow.color : .clear,
                    radius: DSEffect.cardShadowRadius,
                    x: 0,
                    y: DSEffect.cardShadowY
                )
                .contentShape(Circle())
        }
        .buttonStyle(DSPressStyle(.forButton(background: appearance.background, supportsInteractiveGlass: DSPressEffect.supportsInteractiveGlass)))
        .accessibilityLabel(accessibilityLabel)
    }
}
