import SharedArchiveDomain
import SharedFeatureArchiveInterface

@MainActor
public final class FakeArchiveDependency: ArchiveDependency {
    public let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase
    public let saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase

    public init(
        fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase,
        saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase
    ) {
        self.fetchArchiveOverviewUseCase = fetchArchiveOverviewUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.fetchArchiveDisplayModeUseCase = fetchArchiveDisplayModeUseCase
        self.saveArchiveDisplayModeUseCase = saveArchiveDisplayModeUseCase
    }
}
