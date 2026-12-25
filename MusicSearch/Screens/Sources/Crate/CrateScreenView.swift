import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureCrateInterface
import SwiftUI

/// 크레이트(DIG-004). 디깅 화면 위에 쌓인다. 담은 곡을 다시 듣고, 기록하고, 다시 디깅하고, 뺀다.
public struct CrateScreenView: View {
    let model: ScreenModel<CrateViewState, CrateViewAction>
    @State private var toast: DSToastItem?

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: CrateDisplay.title, leading: .back { model.send(.closeTapped) })
            if let state = model.state {
                content(state)
            } else {
                LoadingScreen()
            }
        }
        .background(DSColor.backgroundBase.color)
        .dsToast($toast)
        // 미리듣기가 없는 곡(COM-009-F)
        .sensoryFeedback(.warning, trigger: model.state?.previewUnavailableCount ?? 0)
        .onChange(of: model.state?.previewUnavailableCount ?? 0) { _, _ in
            toast = DSToastItem(message: CrateDisplay.previewUnavailableMessage)
        }
        .sensoryFeedback(.error, trigger: model.state?.removeFailureCount ?? 0)
        .onChange(of: model.state?.removeFailureCount ?? 0) { _, _ in
            toast = DSToastItem(message: CrateDisplay.removeFailureMessage, kind: .error)
        }
    }

    @ViewBuilder
    private func content(_ state: CrateViewState) -> some View {
        switch state.content {
        case .loading:
            LoadingScreen()
        case .failed:
            DSEmptyState(icon: .warning, title: CrateDisplay.loadFailedTitle, actionTitle: CrateDisplay.retryTitle) {
                model.send(.retryTapped)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let entries) where entries.isEmpty:
            DSEmptyState(icon: .carousel, title: CrateDisplay.emptyTitle, message: CrateDisplay.emptyMessage)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let entries):
            List(entries) { entry in
                CrateEntryRow(entry: entry, preview: TrackPreviewDisplay(state.preview, of: entry.id), send: model.send)
                    .plainListRow()
                    .swipeActions {
                        Button(CrateDisplay.removeTitle, role: .destructive) { model.send(.removeTapped(id: entry.id)) }
                    }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

/// 담은 곡, 발견 경로(DIG-005-E), 할 수 있는 일.
private struct CrateEntryRow: View {
    let entry: CrateEntry
    let preview: TrackPreviewDisplay
    let send: (CrateViewAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            PreviewTrackRow(
                title: entry.item.track.title,
                subtitle: CrateDisplay.subtitle(entry.item.track),
                artworkURL: entry.item.track.artworkURL,
                preview: preview
            ) { send(.previewTapped(id: entry.id)) }
            HStack(spacing: DSSpacing.xs) {
                if entry.isRecorded { DSChip(CrateDisplay.recordedTitle, kind: .tag) }
                Text(entry.item.discoveryPath.displayText)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .accessibilityLabel(entry.item.discoveryPath.accessibilityText)
            }
            .padding(.horizontal, DSSpacing.sm)
            HStack(spacing: DSSpacing.xs) {
                chipButton(CrateDisplay.recordTitle) { send(.recordTapped(id: entry.id)) }
                chipButton(CrateDisplay.digTitle) { send(.digTapped(id: entry.id)) }
                chipButton(CrateDisplay.removeTitle) { send(.removeTapped(id: entry.id)) }
            }
            .padding(.horizontal, DSSpacing.sm)
        }
    }

    private func chipButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            DSChip(title, kind: .filter(isSelected: false))
                .frame(minHeight: DSSize.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel("\(title), \(entry.item.track.title)")
    }
}
