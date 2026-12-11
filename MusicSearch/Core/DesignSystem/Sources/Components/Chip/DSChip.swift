import SwiftUI

public enum DSChipKind: Sendable, Equatable {
    /// 선택 가능한 필터
    case filter(isSelected: Bool)
    /// 표시 전용 태그
    case tag
    /// 직접 입력한 태그 (삭제 버튼 포함)
    case input
}

struct DSChipStyle: Equatable {
    let fill: DSColorToken
    let foreground: DSColorToken
    let typography: DSTypographyToken

    init(fill: DSColorToken, foreground: DSColorToken, typography: DSTypographyToken) {
        self.fill = fill
        self.foreground = foreground
        self.typography = typography
    }

    init(kind: DSChipKind) {
        switch kind {
        case .filter(isSelected: true):
            self.init(fill: DSColor.accentPrimary, foreground: DSColor.textOnAccent, typography: DSTypography.labelMd)
        case .filter(isSelected: false), .input:
            self.init(fill: DSColor.surfaceOverlay, foreground: DSColor.textPrimary, typography: DSTypography.labelMd)
        case .tag:
            self.init(fill: DSColor.surfaceOverlay, foreground: DSColor.textPrimary, typography: DSTypography.labelSm)
        }
    }

    static func cornerRadius(for kind: DSChipKind) -> CGFloat {
        kind == .tag ? DSRadius.xs : DSRadius.full
    }
}

/// 짧은 라벨 하나. 필터·태그·입력 태그에 쓴다.
public struct DSChip: View {
    static let removeIconSide: CGFloat = 12

    private let label: String
    private let kind: DSChipKind
    private let onRemove: (() -> Void)?

    public init(_ label: String, kind: DSChipKind, onRemove: (() -> Void)? = nil) {
        self.label = label
        self.kind = kind
        self.onRemove = onRemove
    }

    public var body: some View {
        let style = DSChipStyle(kind: kind)
        HStack(spacing: DSSpacing.xxs) {
            Text(label)
                .dsTypography(style.typography)
                .lineLimit(1)
            if kind == .input, let onRemove {
                removeButton(action: onRemove)
            }
        }
        .foregroundStyle(style.foreground.color)
        .padding(.horizontal, DSSpacing.xs)
        .padding(.vertical, DSSpacing.xxs)
        .background(
            style.fill.color,
            in: RoundedRectangle(cornerRadius: DSChipStyle.cornerRadius(for: kind), style: .continuous)
        )
        .accessibilityElement(children: kind == .input ? .contain : .combine)
        .accessibilityAddTraits(filterTraits)
    }

    static func removeAccessibilityLabel(for label: String) -> String {
        "\(label) 삭제"
    }

    private var filterTraits: AccessibilityTraits {
        guard case .filter(let isSelected) = kind else { return [] }
        return isSelected ? [.isButton, .isSelected] : .isButton
    }

    private func removeButton(action: @escaping () -> Void) -> some View {
        // 시각 크기는 12pt, 터치 영역은 44pt까지 넓힌다.
        let hitInset = (DSSize.touchTarget - Self.removeIconSide) / 2
        return Button(action: action) {
            DSIcon.close.image
                .resizable()
                .scaledToFit()
                .frame(width: Self.removeIconSide, height: Self.removeIconSide)
                .contentShape(Rectangle().inset(by: -hitInset))
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(Self.removeAccessibilityLabel(for: label))
    }
}
