import SwiftUI

/// 캡슐 검색 입력창. 검색어 검증은 화면·도메인이 맡는다.
public struct DSSearchField: View {
    static let searchIconSide: CGFloat = 18
    static let clearIconSide: CGFloat = 14
    static let focusedBorderWidth: CGFloat = 1
    static let clearAccessibilityLabel = "검색어 지우기"

    @Binding private var text: String
    private let placeholder: String
    private let onSubmit: () -> Void
    @FocusState private var isFocused: Bool

    public init(text: Binding<String>, placeholder: String = "아티스트, 곡 제목 검색", onSubmit: @escaping () -> Void = {}) {
        self._text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            DSIcon.search.image
                .resizable()
                .scaledToFit()
                .frame(width: Self.searchIconSide, height: Self.searchIconSide)
                .foregroundStyle(DSColor.textSecondary.color)
                .accessibilityHidden(true)
            TextField(
                "",
                text: $text,
                prompt: Text(placeholder).foregroundStyle(DSColor.textSecondary.color)
            )
            .dsTypography(DSTypography.bodyMd)
            .foregroundStyle(DSColor.textPrimary.color)
            .focused($isFocused)
            .submitLabel(.search)
            .onSubmit(onSubmit)
            if Self.showsClearButton(for: text) {
                clearButton
            }
        }
        .padding(.horizontal, DSSpacing.sm)
        .frame(minHeight: DSSize.touchTarget)
        .background(DSColor.surfaceOverlay.color, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(DSColor.borderDefault.color, lineWidth: Self.focusedBorderWidth)
                .opacity(isFocused ? 1 : 0)
        }
    }

    static func showsClearButton(for text: String) -> Bool {
        !text.isEmpty
    }

    private var clearButton: some View {
        Button {
            text = ""
        } label: {
            DSIcon.close.image
                .resizable()
                .scaledToFit()
                .frame(width: Self.clearIconSide, height: Self.clearIconSide)
                .foregroundStyle(DSColor.textSecondary.color)
                .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(Self.clearAccessibilityLabel)
    }
}
