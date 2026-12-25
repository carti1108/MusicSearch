import MSDesignSystem
import SharedFeatureDiggingInterface
import SharedSearchDomain
import SwiftUI

/// 펼친 발매의 수록곡(DIG-003-H). `List` 안에서 행 여러 개로 나뉜다.
struct DiggingReleaseTrackRows: View {
    let release: DiggingRelease
    let state: DiggingViewState
    let send: (DiggingViewAction) -> Void

    var body: some View {
        switch release.tracks {
        case .loaded(let tracks) where !tracks.isEmpty:
            ForEach(tracks) { track in
                DiggingTrackRow(track: track, subtitle: track.artist, size: .compact, state: state, send: send)
                    .padding(.leading, DSSpacing.md)
            }
        case .loaded:
            secondaryText(DiggingDisplay.emptyTracksTitle)
                .frame(maxWidth: .infinity, minHeight: DSSize.touchTarget)
        case .failed(let failure):
            VStack(spacing: DSSpacing.xs) {
                secondaryText(DiggingDisplay.tracksFailedTitle)
                if let message = DiggingGuide(.clues(selected: .artistAlbums, result: .failed(failure)))?.message {
                    secondaryText(message)
                }
                DSButton(DiggingDisplay.retryTitle, kind: .secondary) { send(.releaseRetryTapped(id: release.id)) }
            }
            .frame(maxWidth: .infinity)
        case .loading, nil:
            DSLoadingIndicator()
                .frame(maxWidth: .infinity, minHeight: DSSize.touchTarget)
        }
    }

    private func secondaryText(_ text: String) -> some View {
        Text(text)
            .dsTypography(DSTypography.bodySm)
            .foregroundStyle(DSColor.textSecondary.color)
    }
}

/// 누르면 미리듣기, 오른쪽 ＋는 크레이트에 담기(DIG-004).
struct DiggingTrackRow: View {
    let track: CatalogTrack
    let subtitle: String
    var size: DSTrackRowSize = .regular
    let state: DiggingViewState
    let send: (DiggingViewAction) -> Void

    private var isInCrate: Bool { state.crateTrackIDs.contains(track.id) }

    var body: some View {
        HStack(spacing: 0) {
            PreviewTrackRow(
                title: track.title,
                subtitle: subtitle,
                artworkURL: track.artworkURL,
                size: size,
                preview: TrackPreviewDisplay(state.preview, of: track.id)
            ) { send(.previewTapped(trackID: track.id)) }
            Button { send(.addToCrateTapped(trackID: track.id)) } label: {
                (isInCrate ? DSIcon.check : DSIcon.plus).image
                    .foregroundStyle(isInCrate ? DSColor.textSecondary.color : DSColor.accentTint.color)
                    .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DSPressStyle(.grow))
            .disabled(isInCrate || state.addingTrackIDs.contains(track.id))
            .accessibilityLabel(DiggingDisplay.addButtonLabel(track, isInCrate: isInCrate))
        }
    }
}
