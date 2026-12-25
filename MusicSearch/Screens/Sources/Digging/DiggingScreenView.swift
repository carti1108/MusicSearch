import MSDesignSystem
import SharedFeatureDiggingInterface
import SharedSearchDomain
import SwiftUI

/// 단서 디깅(DIG-003). 기록 시트나 크레이트에서 시작해 아카이브 탭 위에 쌓인다.
/// 단서를 고르고, 발매를 펼쳐 30초 미리듣기로 듣고, 마음에 드는 곡을 크레이트에 담는다.
public struct DiggingScreenView: View {
    let model: ScreenModel<DiggingViewState, DiggingViewAction>
    @State private var toast: DSToastItem?

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: DiggingDisplay.title, leading: .back { model.send(.closeTapped) }) {
                Button { model.send(.crateTapped) } label: {
                    Text(DiggingDisplay.crateTitle)
                        .dsTypography(DSTypography.labelMd)
                        .foregroundStyle(DSColor.accentTint.color)
                        .frame(minHeight: DSSize.touchTarget)
                }
            }
            if let state = model.state {
                Text(DiggingDisplay.originText(state))
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DSSpacing.md)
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
            toast = DSToastItem(message: DiggingDisplay.previewUnavailableMessage)
        }
        .sensoryFeedback(.error, trigger: model.state?.addFailureCount ?? 0)
        .onChange(of: model.state?.addFailureCount ?? 0) { _, _ in
            toast = DSToastItem(message: DiggingDisplay.addFailureMessage, kind: .error)
        }
        .onChange(of: model.state.flatMap { DiggingGuide($0.content) }) { _, guide in
            guard let guide else { return }
            AccessibilityNotification.Announcement(guide.announcement).post()
        }
    }

    @ViewBuilder
    private func content(_ state: DiggingViewState) -> some View {
        if case .clues(let selected, _) = state.content { clueChips(selected: selected) }
        if let guide = DiggingGuide(state.content) {
            GuideView(guide: guide, send: model.send)
        } else {
            switch state.content {
            case .choosingRelease(let releases):
                releaseCandidates(releases)
            case .clues(_, .releases(let releases)):
                releaseList(releases, state: state)
            case .clues(_, .tracks(let tracks)):
                List(tracks) { trackRow($0, subtitle: DiggingDisplay.trackSubtitle($0), state: state).plainListRow() }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
            case .linking, .linkFailed, .clues:
                LoadingScreen()
            }
        }
    }

    /// 단서 갈래(DIG-003-C).
    private func clueChips(selected: DiggingClue?) -> some View {
        FlowLayout(spacing: DSSpacing.xs) {
            ForEach(DiggingClue.allCases, id: \.self) { clue in
                Button { model.send(.clueTapped(clue)) } label: {
                    DSChip(clue.title, kind: .filter(isSelected: clue == selected))
                        .frame(minHeight: DSSize.touchTarget)
                }
                .buttonStyle(DSPressStyle())
                .accessibilityAddTraits(clue == selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DSSpacing.md)
    }

    // MARK: - 발매 고르기(DIG-006-D)

    private func releaseCandidates(_ releases: [CatalogAlbum]) -> some View {
        List {
            Section {
                ForEach(releases) { release in
                    Button { model.send(.releaseCandidateTapped(id: release.id)) } label: { releaseRow(release) }
                        .buttonStyle(DSPressStyle(.highlight))
                        .plainListRow()
                }
            } header: {
                DSSectionHeader(DiggingDisplay.chooseReleaseTitle)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func releaseRow(_ album: CatalogAlbum) -> some View {
        DSTrackRow(
            title: album.title,
            subtitle: DiggingDisplay.releaseSubtitle(album),
            artwork: .remote(album.artworkURL.flatMap(URL.init(string:))),
            showsMore: false
        )
    }

    // MARK: - 발매와 수록곡(DIG-003-H)

    private func releaseList(_ releases: [DiggingRelease], state: DiggingViewState) -> some View {
        List {
            ForEach(releases) { release in
                Button { model.send(.releaseTapped(id: release.id)) } label: {
                    HStack(spacing: 0) {
                        releaseRow(release.album)
                        Image(systemName: "chevron.down")
                            .foregroundStyle(DSColor.textSecondary.color)
                            .rotationEffect(.degrees(release.isExpanded ? 180 : 0))
                            .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(DSPressStyle(.highlight))
                .accessibilityValue(release.isExpanded ? "펼침" : "접힘")
                .plainListRow()
                if release.isExpanded {
                    tracks(of: release, state: state)
                        .plainListRow()
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder
    private func tracks(of release: DiggingRelease, state: DiggingViewState) -> some View {
        switch release.tracks {
        case .loaded(let tracks) where !tracks.isEmpty:
            ForEach(tracks) { track in
                trackRow(track, subtitle: track.artist, size: .compact, state: state)
                    .padding(.leading, DSSpacing.md)
            }
        case .loaded:
            Text(DiggingDisplay.emptyTracksTitle)
                .dsTypography(DSTypography.bodySm)
                .foregroundStyle(DSColor.textSecondary.color)
                .frame(maxWidth: .infinity, minHeight: DSSize.touchTarget)
        case .failed(let failure):
            VStack(spacing: DSSpacing.xs) {
                Text(DiggingDisplay.tracksFailedTitle)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                if let message = DiggingGuide(.clues(selected: .artistAlbums, result: .failed(failure)))?.message {
                    Text(message)
                        .dsTypography(DSTypography.bodySm)
                        .foregroundStyle(DSColor.textSecondary.color)
                }
                DSButton(DiggingDisplay.retryTitle, kind: .secondary) { model.send(.releaseRetryTapped(id: release.id)) }
            }
            .frame(maxWidth: .infinity)
        case .loading, nil:
            DSLoadingIndicator()
                .frame(maxWidth: .infinity, minHeight: DSSize.touchTarget)
        }
    }

    /// 누르면 미리듣기, 오른쪽 ＋는 크레이트에 담기(DIG-004).
    private func trackRow(
        _ track: CatalogTrack, subtitle: String, size: DSTrackRowSize = .regular, state: DiggingViewState
    ) -> some View {
        let isInCrate = state.crateTrackIDs.contains(track.id)
        return HStack(spacing: 0) {
            PreviewTrackRow(
                title: track.title,
                subtitle: subtitle,
                artworkURL: track.artworkURL,
                size: size,
                preview: TrackPreviewDisplay(state.preview, of: track.id)
            ) { model.send(.previewTapped(trackID: track.id)) }
            Button { model.send(.addToCrateTapped(trackID: track.id)) } label: {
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

private struct GuideView: View {
    let guide: DiggingGuide
    let send: (DiggingViewAction) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DSEmptyState(
            icon: guide.icon,
            title: guide.title,
            message: guide.message,
            actionTitle: guide.retry.map { _ in DiggingDisplay.retryTitle },
            action: guide.retry.map { retry in { send(retry) } }
        )
        .symbolEffect(.pulse, options: .repeating, isActive: guide.isBusy && !reduceMotion)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
