import SwiftUI

/// 내용이 없을 때 보여 주는 안내. 아이콘은 숨기고 제목·설명을 한 요소로 읽는다.
public struct DSEmptyState: View {
    static let iconSide: CGFloat = 32

    private let icon: DSIcon
    private let title: String
    private let message: String?
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(icon: DSIcon = .note, title: String, message: String? = nil, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: DSSpacing.sm) {
            icon.image
                .resizable()
                .scaledToFit()
                .frame(width: Self.iconSide, height: Self.iconSide)
                .foregroundStyle(DSColor.textSecondary.color)
                .accessibilityHidden(true)
            VStack(spacing: DSSpacing.sm) {
                Text(title)
                    .dsTypography(DSTypography.titleMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                if let message {
                    Text(message)
                        .dsTypography(DSTypography.bodySm)
                        .foregroundStyle(DSColor.textSecondary.color)
                }
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Self.accessibilityText(title: title, message: message))
            if let actionTitle, let action {
                DSButton(actionTitle, kind: .secondary, action: action)
            }
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.lg)
    }

    static func accessibilityText(title: String, message: String?) -> String {
        guard let message else { return title }
        return "\(title), \(message)"
    }
}
