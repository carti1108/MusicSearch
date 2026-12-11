import RIBs
import SharedArchiveDomain
import SharedCrateDomain

@MainActor
public protocol GenreCrateDependency: Dependency {
    var fetchGenreCrateUseCase: any FetchGenreCrateUseCase { get }
    /// 하트로 곡 기록을 바로 저장한다(MAP-002).
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    /// 하트를 다시 누르면 방금 저장한 기록을 지운다(MAP-002).
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
}
