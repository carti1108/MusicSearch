import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain

@MainActor
public final class FakeMusicRecognitionDependency: MusicRecognitionDependency {
    public let musicRecognizer: any MusicRecognizer
    public let searchCatalogUseCase: any SearchCatalogUseCase
    public let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    public let sleeper: any Sleeper

    public init(
        musicRecognizer: any MusicRecognizer,
        searchCatalogUseCase: any SearchCatalogUseCase,
        fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase,
        sleeper: any Sleeper
    ) {
        self.musicRecognizer = musicRecognizer
        self.searchCatalogUseCase = searchCatalogUseCase
        self.fetchArchiveRecordIndexUseCase = fetchArchiveRecordIndexUseCase
        self.sleeper = sleeper
    }
}
