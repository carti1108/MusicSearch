import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public final class FakeArchiveEditorDependency: ArchiveEditorDependency {
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let recordCrateItemUseCase: any RecordCrateItemUseCase
    public let suggestGenresUseCase: any SuggestGenresUseCase
    public let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    public let fetchGenreMapUseCase: any FetchGenreMapUseCase
    public let fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase
    public let archiveCalendar: any ArchiveCalendar
    public let fetchChecklistUseCase: any FetchChecklistUseCase
    public let musicAppPreference: any MusicAppPreference
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let findPreviewURLUseCase: any FindPreviewURLUseCase
    public let audioPreviewPlayer: any AudioPreviewPlayer

    public init(
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        recordCrateItemUseCase: any RecordCrateItemUseCase,
        suggestGenresUseCase: any SuggestGenresUseCase,
        fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase,
        fetchGenreMapUseCase: any FetchGenreMapUseCase,
        fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase,
        archiveCalendar: any ArchiveCalendar,
        fetchChecklistUseCase: any FetchChecklistUseCase,
        musicAppPreference: any MusicAppPreference,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        findPreviewURLUseCase: any FindPreviewURLUseCase,
        audioPreviewPlayer: any AudioPreviewPlayer
    ) {
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.recordCrateItemUseCase = recordCrateItemUseCase
        self.suggestGenresUseCase = suggestGenresUseCase
        self.fetchAlbumTracksUseCase = fetchAlbumTracksUseCase
        self.fetchGenreMapUseCase = fetchGenreMapUseCase
        self.fetchArchiveTagsUseCase = fetchArchiveTagsUseCase
        self.archiveCalendar = archiveCalendar
        self.fetchChecklistUseCase = fetchChecklistUseCase
        self.musicAppPreference = musicAppPreference
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.findPreviewURLUseCase = findPreviewURLUseCase
        self.audioPreviewPlayer = audioPreviewPlayer
    }
}
