import SwiftUI
import ComposableArchitecture
import MSDesignSystem
import ArchiveDomain
import FeatureArchiveInterface
import FeatureArchiveSearch
import FeatureArchiveFolder
import FeatureArchiveFolderDetail
import FeatureAddArchive
import ArchiveSharedPresentation

public struct ArchiveView: View {
    @Bindable var store: StoreOf<ArchiveFeature>

    public init(
        store: StoreOf<ArchiveFeature>
    ) {
        self.store = store
    }

    private var filteredTracks: [ArchivedTrack] {
        store.recentTracks.filter { track in
            let introMatch = !store.filterIntroGood || track.isIntroGood
            let middleMatch = !store.filterMiddleGood || track.isGoodUntilMiddle
            let endMatch = !store.filterEndGood || track.isGoodUntilEnd
            let genreMatch = store.selectedGenreFilters.isEmpty || store.selectedGenreFilters.allSatisfy { track.genres.contains($0) }
            
            return introMatch && middleMatch && endMatch && genreMatch
        }
    }

    /// 플로팅 + 버튼(56)과 아래 여백(24)에 마지막 행이 가리지 않게 한다 (80).
    private static let floatingButtonClearance = DSSpacing.xxl + DSSpacing.xl

    private var isConditionFilterActive: Bool {
        store.filterIntroGood || store.filterMiddleGood || store.filterEndGood
    }

    /// 아이콘 색으로 보이던 "필터 적용 중"을 VoiceOver에도 알린다.
    private var filterAccessibilityLabel: String {
        self.isConditionFilterActive ? "필터, 적용 중" : "필터"
    }

    public var body: some View {
        NavigationStack(path: $store.scope(state: \ArchiveFeature.State.path, action: \ArchiveFeature.Action.Cases.path)) {
            ZStack(alignment: .bottom) {
                DSBlurredBackdrop(.dark)

                VStack(spacing: 0) {
                    VStack(spacing: DSSpacing.lg) {
                        ArchiveHeaderView(
                            onSearchTapped: { store.send(.onSearchTapped) },
                            onFolderTapped: { store.send(.onFolderTapped) }
                        )

                        ArchiveDashboardCardsView(
                            totalTracksCount: store.totalTracksCount,
                            topGenreName: store.topGenreName
                        )

                        DSSectionHeader(
                            "최근 기록한 음악",
                            action: .icon(.filter, accessibilityLabel: self.filterAccessibilityLabel) {
                                store.showFilterSheet = true
                            }
                        )
                        .padding(.horizontal, DSSpacing.lg)
                        .padding(.top, DSSpacing.lg)
                        .padding(.bottom, DSSpacing.xs)

                        if !store.availableGenres.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: DSSpacing.xs) {
                                    ForEach(store.availableGenres, id: \.self) { genre in
                                        Button(action: {
                                            store.send(.toggleGenreFilter(genre))
                                        }) {
                                            DSChip(genre, kind: .filter(isSelected: store.selectedGenreFilters.contains(genre)))
                                        }
                                        .buttonStyle(DSPressStyle())
                                    }
                                }
                                .padding(.horizontal, DSSpacing.lg)
                            }
                            .padding(.bottom, DSSpacing.xs)
                        }
                    }

                    List {
                        ForEach(filteredTracks) { track in
                            Button(action: {
                                store.send(.onTrackTapped(track: track))
                            }) {
                                ArchiveTrackRowView(track: track)
                            }
                            .buttonStyle(DSPressStyle())
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 0, leading: DSSpacing.lg, bottom: DSSpacing.md, trailing: DSSpacing.lg))
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    store.send(.onDeleteTapped(track: track))
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollIndicators(.hidden)
                    .scrollContentBackground(.hidden)
                    .safeAreaPadding(.bottom, Self.floatingButtonClearance)
                }

                HStack {
                    Spacer()
                    DSIconButton(.plus, kind: .floating, accessibilityLabel: "기록 추가") {
                        store.send(.onAddTapped)
                    }
                    .padding(.trailing, DSSpacing.lg)
                    .padding(.bottom, DSSpacing.lg)
                }
            }
            .sheet(isPresented: $store.showFilterSheet) {
                ArchiveFilterSheetView(
                    store: store
                )
                    .presentationDetents([.height(300)])
                    .presentationDragIndicator(.visible)
            }
            .sheet(item: $store.scope(state: \.destination, action: \.destination)) { store in
                switch store.case {
                case let .addArchive(scopedStore):
                    AddArchiveView(store: scopedStore)
                case let .editArchive(scopedStore):
                    AddArchiveView(store: scopedStore)
                }
            }
            .onAppear {
                store.send(.onAppear)
            }
        } destination: { store in
            switch store.case {
            case let .search(scopedStore):
                ArchiveSearchView(store: scopedStore)
            case let .folder(scopedStore):
                ArchiveFolderView(store: scopedStore)
            case let .folderDetail(scopedStore):
                ArchiveFolderDetailView(store: scopedStore)
            }
        }
    }
}
