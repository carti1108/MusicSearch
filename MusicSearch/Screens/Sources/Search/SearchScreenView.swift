import MSDesignSystem
import SharedFeatureSearchInterface
import SharedSearchDomain
import SwiftUI

/// ② 곡·앨범 검색. 홈 ＋로 아카이브 탭 위에 쌓인다. 고르면 그 작품으로 채운 기록 시트가 뜨고,
/// 직접 입력은 빈 기록 시트를 띄운다. 저장 뒤에는 이 화면에 남는다.
public struct SearchScreenView: View {
    let model: ScreenModel<SearchViewState, SearchViewAction>

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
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
            .navigationTitle("곡·앨범 검색")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
    }

    /// 시스템 툴바의 뒤로·직접 입력.
    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarTitle(title: "곡·앨범 검색")
        ToolbarItem(placement: .cancellationAction) {
            Button { model.send(.closeTapped) } label: { DSIcon.back.image }
                .accessibilityLabel("뒤로")
        }
        ToolbarItem(placement: .primaryAction) {
            Button { model.send(.manualEntryTapped) } label: { Text("직접 입력").dsTypography(DSTypography.bodyMd) }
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
        Button { model.send(.trackTapped(id: track.id)) } label: {
            DSTrackRow(
                title: track.title,
                subtitle: [track.artist, track.albumTitle].compactMap(\.self).joined(separator: " · "),
                artwork: .remote(track.artworkURL.flatMap(URL.init(string:))),
                showsMore: false
            )
        }
        .buttonStyle(.plain)
        .modifier(SearchResultRowStyle())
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
        .modifier(SearchResultRowStyle())
    }
}

/// 검색 결과 행: 구분선 없이 위아래 4pt씩, 행 사이 8pt를 띄운다.
private struct SearchResultRowStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: DSSpacing.xxs, leading: DSSpacing.md, bottom: DSSpacing.xxs, trailing: DSSpacing.md))
    }
}
