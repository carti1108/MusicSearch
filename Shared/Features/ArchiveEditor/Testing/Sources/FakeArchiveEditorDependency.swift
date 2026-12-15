import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public final class FakeArchiveEditorDependency: ArchiveEditorDependency {
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let suggestGenresUseCase: any SuggestGenresUseCase
    public let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    public let fetchGenreMapUseCase: any FetchGenreMapUseCase
    public let fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase
    public let archiveCalendar: any ArchiveCalendar
    public let fetchChecklistUseCase: any FetchChecklistUseCase

    public init(
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        suggestGenresUseCase: any SuggestGenresUseCase,
        fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase,
        fetchGenreMapUseCase: any FetchGenreMapUseCase,
        fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase,
        archiveCalendar: any ArchiveCalendar,
        fetchChecklistUseCase: any FetchChecklistUseCase
    ) {
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.suggestGenresUseCase = suggestGenresUseCase
        self.fetchAlbumTracksUseCase = fetchAlbumTracksUseCase
        self.fetchGenreMapUseCase = fetchGenreMapUseCase
        self.fetchArchiveTagsUseCase = fetchArchiveTagsUseCase
        self.archiveCalendar = archiveCalendar
        self.fetchChecklistUseCase = fetchChecklistUseCase
    }
}
