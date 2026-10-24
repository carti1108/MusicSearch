import SwiftUI

enum DSToastDismissal {
    /// 타이머를 건 토스트가 아직 떠 있을 때만 닫는다. 더 새 토스트가 떴으면 그대로 둔다.
    static func shouldDismiss(current: DSToastItem?, scheduledID: UUID) -> Bool {
        current?.id == scheduledID
    }
}

struct DSToastPresenter: ViewModifier {
    @Binding var item: DSToastItem?
    let onAction: ((DSToastItem) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let current = item {
                DSToast(current, onAction: actionHandler(for: current))
                    .id(current.id)
                    .padding(.horizontal, DSSpacing.md)
                    .padding(.bottom, DSSpacing.md)
                    .transition(reduceMotion ? .identity : .move(edge: .bottom).combined(with: .opacity))
                    .task(id: current.id) {
                        await dismissAfterDuration(of: current)
                    }
            }
        }
        .animation(reduceMotion ? nil : .spring, value: item?.id)
    }

    private func actionHandler(for current: DSToastItem) -> (() -> Void)? {
        guard let onAction else { return nil }
        return {
            onAction(current)
            item = nil
        }
    }

    private func dismissAfterDuration(of current: DSToastItem) async {
        guard let duration = current.autoDismissDuration(voiceOverEnabled: voiceOverEnabled) else { return }
        do {
            try await Task.sleep(for: duration)
        } catch {
            return // 토스트가 바뀌거나 사라져 타이머가 취소됐다.
        }
        if DSToastDismissal.shouldDismiss(current: item, scheduledID: current.id) {
            item = nil
        }
    }
}

@MainActor
public extension View {
    /// 화면 하단(탭 바 위 16pt)에 토스트를 띄우고 표시 시간이 지나면 닫는다.
    func dsToast(_ item: Binding<DSToastItem?>, onAction: ((DSToastItem) -> Void)? = nil) -> some View {
        modifier(DSToastPresenter(item: item, onAction: onAction))
    }
}
