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
