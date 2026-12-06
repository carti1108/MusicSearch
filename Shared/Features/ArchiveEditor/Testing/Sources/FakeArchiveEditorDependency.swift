import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureSearchInterface
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public final class FakeArchiveEditorDependency: ArchiveEditorDependency {
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let suggestGenresUseCase: any SuggestGenresUseCase
    public let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    public let fetchGenreMapUseCase: any FetchGenreMapUseCase
    public let archiveCalendar: any ArchiveCalendar
    public let searchBuilder: any SearchBuildable

    public init(
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        suggestGenresUseCase: any SuggestGenresUseCase,
        fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase,
        fetchGenreMapUseCase: any FetchGenreMapUseCase,
        archiveCalendar: any ArchiveCalendar,
        searchBuilder: any SearchBuildable
    ) {
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.suggestGenresUseCase = suggestGenresUseCase
        self.fetchAlbumTracksUseCase = fetchAlbumTracksUseCase
        self.fetchGenreMapUseCase = fetchGenreMapUseCase
        self.archiveCalendar = archiveCalendar
        self.searchBuilder = searchBuilder
    }
}
