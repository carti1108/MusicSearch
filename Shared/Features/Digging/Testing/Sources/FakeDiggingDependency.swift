import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureDiggingInterface
import SharedSearchDomain

@MainActor
public final class FakeDiggingDependency: DiggingDependency {
    public let findReleaseUseCase: any FindReleaseUseCase
    public let linkReleaseUseCase: any LinkReleaseUseCase
    public let fetchArtistAlbumsUseCase: any FetchArtistAlbumsUseCase
    public let fetchReleaseTracksUseCase: any FetchAlbumTracksUseCase
    public let searchSampleSourceUseCase: any SearchSampleSourceUseCase
    public let fetchGenreReleasesUseCase: any FetchGenreReleasesUseCase
    public let fetchCrateUseCase: any FetchCrateUseCase
    public let addCrateItemUseCase: any AddCrateItemUseCase
    public let audioPreviewPlayer: any AudioPreviewPlayer

    public init(
        findReleaseUseCase: any FindReleaseUseCase,
        linkReleaseUseCase: any LinkReleaseUseCase,
        fetchArtistAlbumsUseCase: any FetchArtistAlbumsUseCase,
        fetchReleaseTracksUseCase: any FetchAlbumTracksUseCase,
        searchSampleSourceUseCase: any SearchSampleSourceUseCase,
        fetchGenreReleasesUseCase: any FetchGenreReleasesUseCase,
        fetchCrateUseCase: any FetchCrateUseCase,
        addCrateItemUseCase: any AddCrateItemUseCase,
        audioPreviewPlayer: any AudioPreviewPlayer
    ) {
        self.findReleaseUseCase = findReleaseUseCase
        self.linkReleaseUseCase = linkReleaseUseCase
        self.fetchArtistAlbumsUseCase = fetchArtistAlbumsUseCase
        self.fetchReleaseTracksUseCase = fetchReleaseTracksUseCase
        self.searchSampleSourceUseCase = searchSampleSourceUseCase
        self.fetchGenreReleasesUseCase = fetchGenreReleasesUseCase
        self.fetchCrateUseCase = fetchCrateUseCase
        self.addCrateItemUseCase = addCrateItemUseCase
        self.audioPreviewPlayer = audioPreviewPlayer
    }
}
