import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveDependency: Dependency {
    var fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase { get }
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
    var fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase { get }
    var saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase { get }
    var fetchChecklistUseCase: any FetchChecklistUseCase { get }
}
