import RIBs
import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveInfrastructure
import SharedBackendInfrastructure
import SharedCommonDomain
import SharedCrateData
import SharedCrateDomain
import SharedCrateInfrastructure
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreCrate
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearch
import SharedFeatureSearchInterface
import SharedGenreMapData
import SharedGenreMapDomain
import SharedGenreMapInfrastructure
import SharedSearchData
import SharedSearchDomain
import SharedSearchInfrastructure

/// 플랫폼 포트로 DataSource → Repository → UseCase를 만들고 모든 화면의 Dependency를 채운다.
final class RootComponent: EmptyComponent,
    ArchiveDependency, ArchiveFolderDependency, ArchiveFolderDetailDependency, ArchiveEditorDependency,
    SearchDependency, GenreMapDependency, GenreCrateDependency
{
    let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    let fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase
    let saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase
    let fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase
    let fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase
    let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    let fetchFolderContentsUseCase: any FetchFolderContentsUseCase
    let exportPlaylistUseCase: any ExportPlaylistUseCase
    let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    let authorizeMusicUseCase: any AuthorizeMusicUseCase
    let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    let suggestGenresUseCase: any SuggestGenresUseCase
    let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    let searchCatalogUseCase: any SearchCatalogUseCase
    let fetchGenreMapUseCase: any FetchGenreMapUseCase
    let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase
    let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    let archiveCalendar: any ArchiveCalendar
    let findPreviewURLUseCase: any FindPreviewURLUseCase
    let audioPreviewPlayer: any AudioPreviewPlayer
    let sleeper: any Sleeper
    private let viewFactory: any SearchViewFactory & GenreCrateViewFactory

    init(environment: AppEnvironment, viewFactory: any SearchViewFactory & GenreCrateViewFactory) {
        let archive = environment.archiveRepository
        let calendar = environment.archiveCalendar
        let backend = BackendClient(transport: environment.backendTransport)
        let catalog = ITunesMusicCatalog(
            remote: ITunesRemoteDataSourceImpl(transport: environment.iTunesTransport), deviceRegion: environment.deviceRegion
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
        fetchSmartFoldersUseCase = FetchSmartFoldersUseCaseImpl(repository: archive, calendar: calendar)
        fetchArchiveTagsUseCase = FetchArchiveTagsUseCaseImpl(repository: archive)
        fetchArchiveRecordIndexUseCase = FetchArchiveRecordIndexUseCaseImpl(repository: archive)
        fetchFolderContentsUseCase = FetchFolderContentsUseCaseImpl(repository: archive, calendar: calendar)
        exportPlaylistUseCase = environment.exportPlaylistUseCase
        checkMusicAuthorizationUseCase = environment.checkMusicAuthorizationUseCase
        authorizeMusicUseCase = environment.authorizeMusicUseCase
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
        fetchGenreCrateUseCase = FetchGenreCrateUseCaseImpl(
            repository: CrateRepositoryImpl(remote: CrateRemoteDataSourceImpl(client: backend)),
            musicAppPreference: environment.musicAppPreference
        )
        archiveCalendar = calendar
        findPreviewURLUseCase = FindPreviewURLUseCaseImpl(catalog: catalog)
        audioPreviewPlayer = environment.audioPreviewPlayer
        sleeper = environment.sleeper
        self.viewFactory = viewFactory
        super.init()
    }

    /// 장르 맵이 띄우는 자식 크레이트 화면.
    var genreCrateBuilder: any GenreCrateBuildable { GenreCrateBuilder(dependency: self, viewFactory: viewFactory) }
}
