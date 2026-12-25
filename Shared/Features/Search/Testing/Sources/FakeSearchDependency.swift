import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureSearchInterface
import SharedSearchDomain

@MainActor
public final class FakeSearchDependency: SearchDependency {
    public let searchCatalogUseCase: any SearchCatalogUseCase
    public let sleeper: any Sleeper
    public let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let suggestGenresUseCase: any SuggestGenresUseCase
    public let archiveCalendar: any ArchiveCalendar
    public var isMusicRecognitionAvailable: Bool

    public init(
        searchCatalogUseCase: any SearchCatalogUseCase,
        sleeper: any Sleeper,
        fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase,
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        suggestGenresUseCase: any SuggestGenresUseCase,
        archiveCalendar: any ArchiveCalendar,
        isMusicRecognitionAvailable: Bool = false
    ) {
        self.searchCatalogUseCase = searchCatalogUseCase
        self.sleeper = sleeper
        self.fetchArchiveRecordIndexUseCase = fetchArchiveRecordIndexUseCase
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.suggestGenresUseCase = suggestGenresUseCase
        self.archiveCalendar = archiveCalendar
        self.isMusicRecognitionAvailable = isMusicRecognitionAvailable
    }
}
