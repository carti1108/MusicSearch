import SharedArchiveDomain
import SharedFeatureArchiveInterface

@MainActor
public final class FakeArchiveDependency: ArchiveDependency {
    public let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase

    public init(fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase, deleteArchiveItemUseCase: any DeleteArchiveItemUseCase) {
        self.fetchArchiveOverviewUseCase = fetchArchiveOverviewUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
    }
}
