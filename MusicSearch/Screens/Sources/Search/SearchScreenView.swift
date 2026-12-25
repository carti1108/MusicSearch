import MSDesignSystem
import SharedFeatureSearchInterface
import SharedSearchDomain
import SwiftUI

/// ② 곡·앨범 검색. 홈 ＋로 아카이브 탭 위에 쌓인다. 고르면 그 작품으로 채운 기록 시트가 뜨고,
/// 직접 입력은 빈 기록 시트를 띄운다. 저장 뒤에는 이 화면에 남는다.
public struct SearchScreenView: View {
    let model: ScreenModel<SearchViewState, SearchViewAction>
    @State private var toast: DSToastItem?

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "곡·앨범 검색", leading: .back { model.send(.closeTapped) }) {
                Button { model.send(.manualEntryTapped) } label: {
                    Text("직접 입력")
                        .dsTypography(DSTypography.labelMd)
                        .foregroundStyle(DSColor.accentTint.color)
                        .frame(minHeight: DSSize.touchTarget)
                }
            }
            HStack(spacing: DSSpacing.xs) {
                DSSearchField(text: Binding(
                    get: { model.state?.query ?? "" },
                    set: { model.send(.queryChanged($0)) }
                ))
                if model.state?.canRecognizeMusic == true {
                    DSIconButton(.mic, accessibilityLabel: "음악 인식으로 곡 찾기") { model.send(.recognizeMusicTapped) }
                }
            }
            .padding(.horizontal, DSSpacing.md)
            if let state = model.state {
                results(state)
            } else {
                Spacer()
            }
        }
        .background(DSColor.backgroundBase.color)
        .dsToast($toast)
        .sensoryFeedback(.impact(weight: .medium), trigger: model.state?.heartFeedback)
        .onChange(of: model.state?.heartFeedback) { _, feedback in
            if let feedback { toast = DSToastItem(message: SearchDisplay.toastMessage(feedback)) }
        }
    }

    @ViewBuilder
    private func results(_ state: SearchViewState) -> some View {
        if state.isLoading {
            LoadingScreen()
        } else if let notice = state.notice {
            DSEmptyState(icon: .search, title: notice).frame(maxHeight: .infinity)
        } else {
            List {
                if !state.tracks.isEmpty {
                    Section { ForEach(state.tracks) { track in trackRow(track) } } header: { DSSectionHeader("곡") }
                }
                if !state.albums.isEmpty {
                    Section { ForEach(state.albums) { album in albumRow(album) } } header: { DSSectionHeader("앨범") }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func trackRow(_ track: CatalogTrack) -> some View {
        resultRow(
            title: track.title,
            subtitle: [track.artist, track.albumTitle].compactMap(\.self).joined(separator: " · "),
            artworkURL: track.artworkURL,
            isSaved: model.state?.savedResultIDs.contains(track.id) == true,
            onTap: { model.send(.trackTapped(id: track.id)) },
            onHeart: { model.send(.trackHeartTapped(id: track.id)) }
        )
    }

    private func albumRow(_ album: CatalogAlbum) -> some View {
        resultRow(
            title: album.title,
            subtitle: "앨범 · \(album.artist)",
            artworkURL: album.artworkURL,
            isSaved: model.state?.savedResultIDs.contains(album.id) == true,
            onTap: { model.send(.albumTapped(id: album.id)) },
            onHeart: { model.send(.albumHeartTapped(id: album.id)) }
        )
    }

    /// 행을 누르면 기록 화면, 오른쪽 하트는 바로 저장(ARC-003-B, D).
    private func resultRow(
        title: String,
        subtitle: String,
        artworkURL: String?,
        isSaved: Bool,
        onTap: @escaping () -> Void,
        onHeart: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 0) {
            Button(action: onTap) {
                DSTrackRow(
                    title: title,
                    subtitle: subtitle,
                    artwork: .remote(artworkURL.flatMap(URL.init(string:))),
                    showsMore: false
                )
            }
            .buttonStyle(DSPressStyle(.highlight))
            Button(action: onHeart) {
                (isSaved ? DSIcon.heartFill : DSIcon.heart).image
                    .font(.system(size: Self.heartIconSize))
                    .foregroundStyle(isSaved ? DSColor.accentTint.color : DSColor.textSecondary.color)
                    .frame(width: Self.heartTapTarget, height: Self.heartTapTarget)
            }
            .buttonStyle(DSPressStyle(.grow))
            .accessibilityLabel(isSaved ? "아카이브에 있음, \(title)" : "아카이브에 담기, \(title)")
        }
        .plainListRow()
    }

    private static let heartIconSize: CGFloat = 20
    private static let heartTapTarget: CGFloat = 44
}

/// 검색 화면 글자(ARC-003-D).
enum SearchDisplay {
    static func toastMessage(_ feedback: SearchHeartFeedback) -> String {
        switch feedback.kind {
        case .saved: "아카이브에 담았어요"
        case .removed: "아카이브에서 뺐어요"
        }
    }
}

