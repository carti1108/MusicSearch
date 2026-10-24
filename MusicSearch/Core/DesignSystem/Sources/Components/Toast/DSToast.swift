import SwiftUI

public enum DSToastKind: Sendable {
    case info
    case success
    case error

    var icon: DSIcon {
        switch self {
        case .info: .note
        case .success: .check
        case .error: .warning
        }
    }

    var iconColor: DSColorToken {
        switch self {
        case .info: DSColor.textPrimary
        case .success: DSColor.statusSuccess
        case .error: DSColor.statusError
        }
    }
}

public struct DSToastItem: Identifiable, Equatable, Sendable {
    static let durationWithoutAction: Duration = .seconds(2.5)
    static let durationWithAction: Duration = .seconds(4)

    public let id: UUID
    public let message: String
    public let kind: DSToastKind
    public let actionTitle: String?

    public init(message: String, kind: DSToastKind = .info, actionTitle: String? = nil) {
        self.id = UUID()
        self.message = message
        self.kind = kind
        self.actionTitle = actionTitle
    }

    /// VoiceOver 사용자가 액션을 찾아갈 시간을 보장하려고, 액션이 있으면 자동으로 닫지 않는다.
    func autoDismissDuration(voiceOverEnabled: Bool) -> Duration? {
        voiceOverEnabled && actionTitle != nil ? nil : displayDuration
    }

    /// 액션이 있으면 누를 시간을 더 준다.
    public var displayDuration: Duration {
        actionTitle == nil ? Self.durationWithoutAction : Self.durationWithAction
    }
}

/// 짧은 알림 한 줄. 나타날 때 VoiceOver로 메시지를 공지한다.
public struct DSToast: View {
    static let iconSide: CGFloat = 18
    static let messageLineLimit = 2

    private let item: DSToastItem
    private let onAction: (() -> Void)?

    public init(_ item: DSToastItem, onAction: (() -> Void)? = nil) {
        self.item = item
        self.onAction = onAction
    }

    public var body: some View {
        HStack(spacing: DSSpacing.sm) {
            item.kind.icon.image
                .resizable()
                .scaledToFit()
                .frame(width: Self.iconSide, height: Self.iconSide)
                .foregroundStyle(item.kind.iconColor.color)
                .accessibilityHidden(true)
            Text(item.message)
                .dsTypography(DSTypography.bodySm)
                .foregroundStyle(DSColor.textPrimary.color)
                .lineLimit(Self.messageLineLimit)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let actionTitle = item.actionTitle, let onAction {
                Button(action: onAction) {
                    Text(actionTitle)
                        .dsTypography(DSTypography.labelMd)
                        .foregroundStyle(DSColor.accentTint.color)
                        .frame(minHeight: DSSize.touchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.sm)
        .dsSurface(.medium, cornerRadius: DSRadius.xl)
        .accessibilityElement(children: .contain)
        .onAppear {
            AccessibilityNotification.Announcement(item.message).post()
        }
    }
}
