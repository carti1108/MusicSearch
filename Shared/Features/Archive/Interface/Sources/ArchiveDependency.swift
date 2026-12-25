import RIBs
import SharedArchiveDomain
import SharedCommonDomain

@MainActor
public protocol ArchiveDependency: Dependency {
    var fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase { get }
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
    var fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase { get }
    var saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase { get }
    var fetchChecklistUseCase: any FetchChecklistUseCase { get }
    /// 상단 크레이트 버튼에 보일 곡 수(DIG-004-J).
    var fetchCrateUseCase: any FetchCrateUseCase { get }
    /// 길게 누르기 메뉴의 듣기가 열 앱(SET-002, ARC-023).
    var musicAppPreference: any MusicAppPreference { get }
}
