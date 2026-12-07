import Foundation
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedSearchDomain
import SharedSearchTesting

/// 기록 시트 Example의 mock 데이터. 네트워크 없이 Testing 대역만 쓴다.
@MainActor
enum ArchiveEditorExampleData {
    static let alison = CatalogTrack(
        id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive",
        albumTitle: "Souvlaki", releaseDate: CivilDate(year: 1993, month: 6, day: 1)
    )

    static let souvlaki = CatalogAlbum(
        id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
        releaseDate: CivilDate(year: 1993, month: 6, day: 1)
    )

    static let savedItem = ArchiveItem(
        id: ArchiveItemID("example-1"), kind: .track, title: "Only Shallow", artist: "My Bloody Valentine",
        genreIDs: ["shoegaze"], rating: 4.5, listenDate: Timestamp(secondsSince1970: 1_764_547_200)
    )

    static func makeDependency() -> FakeArchiveEditorDependency {
        let calendar = FixedOffsetArchiveCalendar(
            offsetSeconds: koreaOffsetSeconds,
            now: Timestamp(secondsSince1970: Date().timeIntervalSince1970)
        )
        return FakeArchiveEditorDependency(
            saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                repository: InMemoryArchiveRepository(items: [savedItem]),
                idGenerator: SequentialArchiveItemIDGenerator(),
                calendar: calendar
            ),
            suggestGenresUseCase: SuggestGenresUseCaseImpl(repository: FakeGenreSuggestionRepository(suggest: .success([
                GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock"),
                GenreSuggestion(id: "dream-pop", displayName: "Dream Pop", categoryId: "pop"),
            ]))),
            fetchAlbumTracksUseCase: FetchAlbumTracksUseCaseImpl(catalog: FakeMusicCatalog(albumTracks: .success(souvlakiTracks))),
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(
                repository: FakeGenreMapRepository(genreMap: .success(genreNodes)),
                cache: InMemoryGenreMapCache(),
                bundledNodes: []
            ),
            archiveCalendar: calendar
        )
    }

    private static let koreaOffsetSeconds = 9 * 3_600

    private static let souvlakiTracks = ["Alison", "Machine Gun", "40 Days", "Sing", "Here She Comes", "Souvlaki Space Station"]
        .enumerated()
        .map { index, title in
            CatalogTrack(id: CatalogID(provider: "itunes", value: "\(200 + index)"), title: title, artist: "Slowdive")
        }

    private static let genreNodes = [
        ("shoegaze", "Shoegaze", "rock"), ("dream-pop", "Dream Pop", "pop"), ("post-rock", "Post-Rock", "rock"),
        ("slowcore", "Slowcore", "rock"), ("indie-rock", "Indie Rock", "rock"), ("noise-pop", "Noise Pop", "pop"),
        ("ambient", "Ambient", "electronic"), ("trip-hop", "Trip-Hop", "electronic"), ("city-pop", "City Pop", "pop"),
        ("neo-soul", "Neo-Soul", "rnb"),
    ].map { id, name, category in
        GenreMapNode(id: id, displayName: name, categoryId: category, x: 0, y: 0, parentIds: [], neighborIds: [])
    }
}
