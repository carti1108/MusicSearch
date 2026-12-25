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
import SharedFeatureCrateInterface
import SharedFeatureDiggingInterface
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
    SearchDependency, GenreMapDependency, SettingsDependency, MyChecklistDependency, StatsDependency,
    DiggingDependency, CrateDependency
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
    let fetchSelectedMusicAppUseCase: any FetchSelectedMusicAppUseCase
    let saveSelectedMusicAppUseCase: any SaveSelectedMusicAppUseCase
    let fetchAppearanceModeUseCase: any FetchAppearanceModeUseCase
    let saveAppearanceModeUseCase: any SaveAppearanceModeUseCase
    let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    let suggestGenresUseCase: any SuggestGenresUseCase
    let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    let searchCatalogUseCase: any SearchCatalogUseCase
    let fetchGenreMapUseCase: any FetchGenreMapUseCase
    let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase
    let archiveCalendar: any ArchiveCalendar
    let findPreviewURLUseCase: any FindPreviewURLUseCase
    let audioPreviewPlayer: any AudioPreviewPlayer
    let fetchCrateUseCase: any FetchCrateUseCase
    let addCrateItemUseCase: any AddCrateItemUseCase
    let removeCrateItemUseCase: any RemoveCrateItemUseCase
    let recordCrateItemUseCase: any RecordCrateItemUseCase
    let linkReleaseUseCase: any LinkReleaseUseCase
    let findReleaseUseCase: any FindReleaseUseCase
    let fetchArtistAlbumsUseCase: any FetchArtistAlbumsUseCase
    let fetchReleaseTracksUseCase: any FetchAlbumTracksUseCase
    let searchSampleSourceUseCase: any SearchSampleSourceUseCase
    let fetchGenreReleasesUseCase: any FetchGenreReleasesUseCase
    let isMusicRecognitionAvailable: Bool
    let sleeper: any Sleeper

    init(environment: AppEnvironment) {
        let archive = ArchiveRepositoryImpl(local: environment.archiveLocalDataSource)
        let crate = CrateRepositoryImpl(local: environment.crateLocalDataSource)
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
        exportPlaylistUseCase = ExportPlaylistUseCaseImpl(playlistService: environment.musicPlaylistService)
        checkMusicAuthorizationUseCase = environment.checkMusicAuthorizationUseCase
        authorizeMusicUseCase = environment.authorizeMusicUseCase
        disconnectMusicUseCase = environment.disconnectMusicUseCase
        fetchMusicAccountNameUseCase = environment.fetchMusicAccountNameUseCase
        musicAppPreference = environment.musicAppPreference
        fetchSelectedMusicAppUseCase = FetchSelectedMusicAppUseCaseImpl(preference: environment.musicAppPreference)
        saveSelectedMusicAppUseCase = SaveSelectedMusicAppUseCaseImpl(preference: environment.musicAppPreference)
        fetchAppearanceModeUseCase = FetchAppearanceModeUseCaseImpl(preference: environment.appearancePreference)
        saveAppearanceModeUseCase = SaveAppearanceModeUseCaseImpl(preference: environment.appearancePreference)
        let saveArchiveItem = SaveArchiveItemUseCaseImpl(
            repository: archive, idGenerator: environment.archiveItemIDGenerator, calendar: calendar
        )
        saveArchiveItemUseCase = saveArchiveItem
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
        fetchCrateUseCase = FetchCrateUseCaseImpl(crateRepository: crate, archiveRepository: archive)
        addCrateItemUseCase = AddCrateItemUseCaseImpl(
            repository: crate, idGenerator: environment.archiveItemIDGenerator, calendar: calendar
        )
        removeCrateItemUseCase = RemoveCrateItemUseCaseImpl(repository: crate)
        recordCrateItemUseCase = RecordCrateItemUseCaseImpl(saveArchiveItemUseCase: saveArchiveItem, crateRepository: crate)
        // 디깅은 아티스트의 앨범을 조회할 수 있는 iTunes에서 찾는다. 수록곡과 샘플 원곡도 미리듣기 주소가 함께 오는 iTunes를 쓴다(DIG-006).
        linkReleaseUseCase = LinkReleaseUseCaseImpl(repository: archive)
        findReleaseUseCase = FindReleaseUseCaseImpl(catalog: iTunesCatalog)
        fetchArtistAlbumsUseCase = FetchArtistAlbumsUseCaseImpl(catalog: iTunesCatalog)
        fetchReleaseTracksUseCase = FetchAlbumTracksUseCaseImpl(catalog: iTunesCatalog)
        searchSampleSourceUseCase = SearchSampleSourceUseCaseImpl(catalog: iTunesCatalog)
        fetchGenreReleasesUseCase = FetchGenreReleasesUseCaseImpl(catalog: iTunesCatalog)
        isMusicRecognitionAvailable = environment.musicRecognizer != nil
        sleeper = environment.sleeper
        super.init()
    }
}
