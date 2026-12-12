import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedCrateDomain
import SharedSearchDomain

@MainActor
public protocol GenreCrateDependency: Dependency {
    var fetchGenreCrateUseCase: any FetchGenreCrateUseCase { get }
    /// 하트로 곡 기록을 바로 저장한다(MAP-002).
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    /// 하트를 다시 누르면 방금 저장한 기록을 지운다(MAP-002).
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
    /// 이미 아카이브에 있는 곡은 처음부터 채운 하트로 보인다(ARC-003-D).
    var fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
    /// 크레이트 곡에는 iTunes ID가 없어 제목·아티스트로 미리듣기 주소를 찾는다(COM-009-H).
    var findPreviewURLUseCase: any FindPreviewURLUseCase { get }
    /// 앱 전체가 함께 쓰는 30초 미리듣기 재생기(COM-009-E).
    var audioPreviewPlayer: any AudioPreviewPlayer { get }
}
