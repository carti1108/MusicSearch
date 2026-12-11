import SharedArchiveDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

@MainActor
public final class FakeGenreCrateDependency: GenreCrateDependency {
    public let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let archiveCalendar: any ArchiveCalendar

    public init(
        fetchGenreCrateUseCase: any FetchGenreCrateUseCase,
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        archiveCalendar: any ArchiveCalendar
    ) {
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.archiveCalendar = archiveCalendar
    }
}
