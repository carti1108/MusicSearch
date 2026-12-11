import SwiftUI

public enum DSSectionHeaderAction {
    case none
    case text(String, action: () -> Void)
    case icon(DSIcon, accessibilityLabel: String, action: () -> Void)
}

/// 구역 제목과 선택적인 오른쪽 액션.
public struct DSSectionHeader: View {
    static let actionIconSide: CGFloat = 22

    private let title: String
    private let action: DSSectionHeaderAction

    public init(_ title: String, action: DSSectionHeaderAction = .none) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Text(title)
                .dsTypography(DSTypography.headlineMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            actionView
        }
        .padding(.vertical, DSSpacing.xs)
    }

    @ViewBuilder
    private var actionView: some View {
        switch action {
        case .none:
            EmptyView()
        case .text(let label, let perform):
            Button(action: perform) {
                Text(label)
                    .dsTypography(DSTypography.labelMd)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .frame(minHeight: DSSize.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DSPressStyle())
        case .icon(let icon, let label, let perform):
            Button(action: perform) {
                icon.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.actionIconSide, height: Self.actionIconSide)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DSPressStyle())
            .accessibilityLabel(label)
        }
    }
}
