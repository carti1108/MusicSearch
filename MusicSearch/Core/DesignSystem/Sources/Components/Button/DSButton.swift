import SwiftUI

public enum DSButtonKind: Sendable {
    case primary
    case secondary
    case destructive
}

/// 텍스트 캡슐 버튼.
public struct DSButton: View {
    static let verticalPadding: CGFloat = 10
    static let loadingAccessibilityValue = "불러오는 중"

    private let title: String
    private let kind: DSButtonKind
    private let isLoading: Bool
    private let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    public init(_ title: String, kind: DSButtonKind = .primary, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.kind = kind
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        let appearance = DSButtonAppearance(kind: kind, isEnabled: isEnabled)
        Button {
            if Self.performsAction(isLoading: isLoading) {
                action()
            }
        } label: {
            ZStack {
                Text(title)
                    .dsTypography(DSTypography.titleMd)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(appearance.foreground.color)
                }
            }
            .foregroundStyle(appearance.foreground.color)
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, Self.verticalPadding)
            .frame(minWidth: appearance.minSide, minHeight: appearance.minSide)
            .modifier(DSButtonBackground(background: appearance.background))
            .contentShape(Capsule())
        }
        .buttonStyle(DSPressStyle(.forButton(background: appearance.background, supportsInteractiveGlass: DSPressEffect.supportsInteractiveGlass)))
        .accessibilityValue(isLoading ? Self.loadingAccessibilityValue : "")
    }

    static func performsAction(isLoading: Bool) -> Bool {
        !isLoading
    }
}
