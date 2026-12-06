import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveDependency: Dependency {
    var fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase { get }
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
}
