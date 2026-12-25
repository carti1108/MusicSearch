import MSDesignSystem
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain
import SwiftUI
import UIKit

/// 음악 인식(SRC-013). 검색 화면 위에 쌓인다. 열리면 바로 듣고, 후보에서 고르면 그 곡으로 채운 기록 시트가 뜬다.
public struct MusicRecognitionScreenView: View {
    let model: ScreenModel<MusicRecognitionViewState, MusicRecognitionViewAction>
    @Environment(\.openURL) private var openURL

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: MusicRecognitionDisplay.title, leading: .back { model.send(.closeTapped) })
            if let state = model.state {
                content(state)
            } else {
                LoadingScreen()
            }
        }
        .background(DSColor.backgroundBase.color)
        .onChange(of: model.state, initial: true) { _, state in
            guard let state else { return }
            AccessibilityNotification.Announcement(MusicRecognitionDisplay.announcement(state)).post()
        }
    }

    @ViewBuilder
    private func content(_ state: MusicRecognitionViewState) -> some View {
        if case let .found(track, candidates) = state {
            CandidateList(track: track, candidates: candidates, send: model.send)
        } else if let guide = MusicRecognitionGuide(state) {
            GuideView(guide: guide, perform: perform)
        }
    }

    private func perform(_ action: MusicRecognitionGuide.Button.Action) {
        switch action {
        case .send(let action):
            model.send(action)
        case .openSettings:
            URL(string: UIApplication.openSettingsURLString).map { openURL($0) }
        }
    }
}

private struct GuideView: View {
    let guide: MusicRecognitionGuide
    let perform: (MusicRecognitionGuide.Button.Action) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: DSSpacing.xs) {
            DSEmptyState(icon: guide.icon, title: guide.title, message: guide.message)
                .symbolEffect(.pulse, options: .repeating, isActive: guide.isBusy && !reduceMotion)
            ForEach(Array(guide.buttons.enumerated()), id: \.element.title) { index, button in
                DSButton(button.title, kind: index == 0 && !guide.isBusy ? .primary : .secondary) { perform(button.action) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// 인식한 곡의 카탈로그 후보. 누르면 기록 시트가 뜬다.
private struct CandidateList: View {
    let track: RecognizedTrack
    let candidates: [CatalogTrack]
    let send: (MusicRecognitionViewAction) -> Void

    var body: some View {
        List {
            Section {
                ForEach(candidates) { candidate in
                    Button { send(.trackTapped(id: candidate.id)) } label: {
                        DSTrackRow(
                            title: candidate.title,
                            subtitle: [candidate.artist, candidate.albumTitle].compactMap(\.self).joined(separator: " · "),
                            artwork: .remote(candidate.artworkURL.flatMap(URL.init(string:))),
                            showsMore: false
                        )
                    }
                    .buttonStyle(DSPressStyle(.highlight))
                    .plainListRow()
                }
            } header: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(MusicRecognitionDisplay.trackText(track))
                        .dsTypography(DSTypography.bodySm)
                        .foregroundStyle(DSColor.textSecondary.color)
                    DSSectionHeader(
                        MusicRecognitionDisplay.candidatesTitle,
                        action: .text(MusicRecognitionDisplay.listenAgainTitle) { send(.listenTapped) }
                    )
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}
