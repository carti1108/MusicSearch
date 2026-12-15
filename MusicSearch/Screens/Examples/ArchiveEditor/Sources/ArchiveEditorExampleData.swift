import Foundation
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedSearchDomain
import SharedSearchTesting

/// 기록 시트 Example 조립. mock 데이터는 각 영역 Testing의 `mocks`를 쓴다.
@MainActor
enum ArchiveEditorExampleData {
    static let searchedTrack = CatalogTrack.mocks[0]
    static let searchedAlbum = CatalogAlbum.mocks[0]
    static let savedItem = ArchiveItem.mocks[1]

    static func makeDependency() -> FakeArchiveEditorDependency {
        let calendar = FixedOffsetArchiveCalendar(
            offsetSeconds: koreaOffsetSeconds,
            now: Timestamp(secondsSince1970: Date().timeIntervalSince1970)
        )
        return FakeArchiveEditorDependency(
            saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                repository: InMemoryArchiveRepository(items: ArchiveItem.mocks),
                idGenerator: SequentialArchiveItemIDGenerator(),
                calendar: calendar
            ),
            suggestGenresUseCase: SuggestGenresUseCaseImpl(
                repository: FakeGenreSuggestionRepository(suggest: .success(GenreSuggestion.mocks))
            ),
            fetchAlbumTracksUseCase: FetchAlbumTracksUseCaseImpl(
                catalog: FakeMusicCatalog(albumTracks: .success(CatalogTrack.souvlakiTracks))
            ),
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(
                repository: FakeGenreMapRepository(genreMap: .success(GenreMapNode.mocks)),
                cache: InMemoryGenreMapCache(),
                bundledNodes: []
            ),
            fetchArchiveTagsUseCase: FetchArchiveTagsUseCaseImpl(repository: InMemoryArchiveRepository(items: [
                ArchiveItem(
                    id: ArchiveItemID("tag-sample"), kind: .track, title: "Alison", artist: "Slowdive",
                    genreIDs: ["shoegaze"], tags: ["#새벽", "#드라이브"], rating: 4, listenDate: Timestamp(secondsSince1970: 0)
                ),
            ])),
            archiveCalendar: calendar,
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: StubChecklistPreference())
        )
    }

    private static let koreaOffsetSeconds = 9 * 3_600
}
