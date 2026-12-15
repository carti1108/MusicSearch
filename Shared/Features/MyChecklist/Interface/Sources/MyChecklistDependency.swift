import RIBs
import SharedArchiveDomain

@MainActor
public protocol MyChecklistDependency: Dependency {
    var fetchChecklistUseCase: any FetchChecklistUseCase { get }
    var saveChecklistUseCase: any SaveChecklistUseCase { get }
    /// 새 체크 항목 ID를 만든다. 기록 ID와 같은 생성기를 쓴다.
    var archiveItemIDGenerator: any ArchiveItemIDGenerator { get }
}
