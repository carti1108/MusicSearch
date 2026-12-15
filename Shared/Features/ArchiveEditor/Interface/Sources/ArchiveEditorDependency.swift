import RIBs
import SharedArchiveDomain
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public protocol ArchiveEditorDependency: Dependency {
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    var suggestGenresUseCase: any SuggestGenresUseCase { get }
    var fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase { get }
    var fetchGenreMapUseCase: any FetchGenreMapUseCase { get }
    var fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
    var fetchChecklistUseCase: any FetchChecklistUseCase { get }
}
