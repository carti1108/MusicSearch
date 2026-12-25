import RIBs
import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveInfrastructure
import SharedBackendInfrastructure
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearch
import SharedFeatureSearchInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSettingsInterface
import SharedFeatureStatsInterface
import SharedGenreMapData
import SharedGenreMapDomain
import SharedGenreMapInfrastructure
import SharedSearchData
import SharedSearchDomain
import SharedSearchInfrastructure

/// 플랫폼 포트로 DataSource → Repository → UseCase를 만들고 모든 화면의 Dependency를 채운다.
final class RootComponent: EmptyComponent,
    ArchiveDependency, ArchiveFolderDependency, ArchiveFolderDetailDependency, ArchiveEditorDependency,
    SearchDependency, GenreMapDependency, SettingsDependency, MyChecklistDependency, StatsDependency
{
    let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    let fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase
    let saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase
    let fetchChecklistUseCase: any FetchChecklistUseCase
    let saveChecklistUseCase: any SaveChecklistUseCase
    let archiveItemIDGenerator: any ArchiveItemIDGenerator
    let fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase
    let fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase
    let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    let fetchFolderContentsUseCase: any FetchFolderContentsUseCase
    let fetchArtistStatsUseCase: any FetchArtistStatsUseCase
    let exportPlaylistUseCase: any ExportPlaylistUseCase
    let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    let authorizeMusicUseCase: any AuthorizeMusicUseCase
    let disconnectMusicUseCase: any DisconnectMusicUseCase
    let fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase
    let musicAppPreference: any MusicAppPreference
    let appearancePreference: any AppearancePreference
    let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    let suggestGenresUseCase: any SuggestGenresUseCase
    let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    let searchCatalogUseCase: any SearchCatalogUseCase
    let fetchGenreMapUseCase: any FetchGenreMapUseCase
    let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase
    let archiveCalendar: any ArchiveCalendar
    let findPreviewURLUseCase: any FindPreviewURLUseCase
    let audioPreviewPlayer: any AudioPreviewPlayer
    let isMusicRecognitionAvailable: Bool
    let sleeper: any Sleeper

    init(environment: AppEnvironment) {
        let archive = environment.archiveRepository
        let calendar = environment.archiveCalendar
        let backend = BackendClient(transport: environment.backendTransport)
        // 검색·앨범 수록곡은 백엔드를 거친 Spotify, 미리듣기 주소는 iTunes에서 따로 찾는다(ADR-0025, COM-009-H).
        let catalog = BackendMusicCatalog(
            remote: SearchRemoteDataSourceImpl(client: backend), deviceRegion: environment.deviceRegion
        )
        // iTunes 요청 한도와 캐시는 이 인스턴스가 들고 있다. iTunes를 쓰는 조회는 모두 이것을 같이 쓴다.
        let iTunesCatalog = ITunesMusicCatalog(
            remote: ITunesRemoteDataSourceImpl(transport: environment.iTunesTransport, sleeper: environment.sleeper),
            deviceRegion: environment.deviceRegion
        )
        let fetchGenreMap = FetchGenreMapUseCaseImpl(
            repository: GenreMapRepositoryImpl(remote: GenreMapRemoteDataSourceImpl(client: backend)),
            cache: environment.genreMapCache,
            bundledNodes: environment.bundledGenreMapNodes
        )

        fetchArchiveOverviewUseCase = FetchArchiveOverviewUseCaseImpl(repository: archive)
        deleteArchiveItemUseCase = DeleteArchiveItemUseCaseImpl(repository: archive)
        fetchArchiveDisplayModeUseCase = FetchArchiveDisplayModeUseCaseImpl(preference: environment.archiveDisplayPreference)
        saveArchiveDisplayModeUseCase = SaveArchiveDisplayModeUseCaseImpl(preference: environment.archiveDisplayPreference)
        fetchChecklistUseCase = FetchChecklistUseCaseImpl(preference: environment.checklistPreference)
        saveChecklistUseCase = SaveChecklistUseCaseImpl(preference: environment.checklistPreference)
        archiveItemIDGenerator = environment.archiveItemIDGenerator
        fetchSmartFoldersUseCase = FetchSmartFoldersUseCaseImpl(repository: archive, calendar: calendar)
        fetchArchiveTagsUseCase = FetchArchiveTagsUseCaseImpl(repository: archive)
        fetchArchiveRecordIndexUseCase = FetchArchiveRecordIndexUseCaseImpl(repository: archive)
        fetchFolderContentsUseCase = FetchFolderContentsUseCaseImpl(repository: archive, calendar: calendar)
        fetchArtistStatsUseCase = FetchArtistStatsUseCaseImpl(repository: archive)
        exportPlaylistUseCase = environment.exportPlaylistUseCase
        checkMusicAuthorizationUseCase = environment.checkMusicAuthorizationUseCase
        authorizeMusicUseCase = environment.authorizeMusicUseCase
        disconnectMusicUseCase = environment.disconnectMusicUseCase
        fetchMusicAccountNameUseCase = environment.fetchMusicAccountNameUseCase
        musicAppPreference = environment.musicAppPreference
        appearancePreference = environment.appearancePreference
        saveArchiveItemUseCase = SaveArchiveItemUseCaseImpl(
            repository: archive, idGenerator: environment.archiveItemIDGenerator, calendar: calendar
        )
        suggestGenresUseCase = SuggestGenresUseCaseImpl(
            repository: GenreSuggestionRepositoryImpl(remote: GenreSuggestionRemoteDataSourceImpl(client: backend))
        )
        fetchAlbumTracksUseCase = FetchAlbumTracksUseCaseImpl(catalog: catalog)
        searchCatalogUseCase = SearchCatalogUseCaseImpl(catalog: catalog)
        fetchGenreMapUseCase = fetchGenreMap
        fetchGenreMapSnapshotUseCase = FetchGenreMapSnapshotUseCaseImpl(
            fetchGenreMapUseCase: fetchGenreMap, archiveRepository: archive, classifyGenreMapUseCase: ClassifyGenreMapUseCaseImpl()
        )
        archiveCalendar = calendar
        findPreviewURLUseCase = FindPreviewURLUseCaseImpl(catalog: iTunesCatalog)
        audioPreviewPlayer = environment.audioPreviewPlayer
        isMusicRecognitionAvailable = environment.musicRecognizer != nil
        sleeper = environment.sleeper
        super.init()
    }
}
