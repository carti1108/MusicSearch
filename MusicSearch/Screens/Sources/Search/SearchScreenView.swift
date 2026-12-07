import MSDesignSystem
import SharedFeatureSearchInterface
import SharedSearchDomain
import SwiftUI

/// ② 곡·앨범 검색. 홈 ＋로 아카이브 탭 위에 쌓인다. 고르면 그 작품으로 채운 기록 시트가 뜨고,
/// 직접 입력은 빈 기록 시트를 띄운다. 저장 뒤에는 이 화면에 남는다.
public struct SearchScreenView: View {
    let model: ScreenModel<SearchViewState, SearchViewAction>

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "곡·앨범 검색", leading: .back { model.send(.closeTapped) }) {
                DSButton("직접 입력", kind: .secondary) { model.send(.manualEntryTapped) }
            }
            DSSearchField(text: Binding(
                get: { model.state?.query ?? "" },
                set: { model.send(.queryChanged($0)) }
            ))
            .padding(.horizontal, DSSpacing.md)
            if let state = model.state {
                results(state)
            } else {
                Spacer()
            }
        }
        .background(DSColor.backgroundBase.color)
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
        Button { model.send(.trackTapped(id: track.id)) } label: {
            DSTrackRow(
                title: track.title,
                subtitle: [track.artist, track.albumTitle].compactMap(\.self).joined(separator: " · "),
                artwork: .remote(track.artworkURL.flatMap(URL.init(string:))),
                showsMore: false
            )
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
    }

    private func albumRow(_ album: CatalogAlbum) -> some View {
        Button { model.send(.albumTapped(id: album.id)) } label: {
            DSTrackRow(
                title: album.title,
                subtitle: "앨범 · \(album.artist)",
                artwork: .remote(album.artworkURL.flatMap(URL.init(string:))),
                showsMore: false
            )
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
    }
}
