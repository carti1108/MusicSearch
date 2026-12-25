import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

@MainActor
public protocol SearchDependency: Dependency {
    var searchCatalogUseCase: any SearchCatalogUseCase { get }
    var sleeper: any Sleeper { get }
    /// 결과가 이미 아카이브에 있는지 가린다(ARC-003).
    var fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase { get }
    /// 하트로 바로 저장하고, 다시 누르면 지운다(ARC-003-D).
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
    /// 하트로 저장할 세부장르를 제안받는다(REC-001-E).
    var suggestGenresUseCase: any SuggestGenresUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
    /// 플랫폼에 음악 인식기가 있는지(SRC-013-B).
    var isMusicRecognitionAvailable: Bool { get }
}
