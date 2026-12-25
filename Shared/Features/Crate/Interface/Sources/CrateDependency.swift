import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

@MainActor
public protocol CrateDependency: Dependency {
    var fetchCrateUseCase: any FetchCrateUseCase { get }
    var removeCrateItemUseCase: any RemoveCrateItemUseCase { get }
    /// 30초 미리듣기 주소 찾기와 재생기(COM-009).
    var findPreviewURLUseCase: any FindPreviewURLUseCase { get }
    var audioPreviewPlayer: any AudioPreviewPlayer { get }
}
