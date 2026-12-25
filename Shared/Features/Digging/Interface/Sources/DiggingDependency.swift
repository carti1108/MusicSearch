import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

/// 발매·곡 조회는 모두 iTunes를 쓰고, 미리듣기와 요청 한도를 같이 쓴다(DIG-006, COM-009-H).
@MainActor
public protocol DiggingDependency: Dependency {
    var findReleaseUseCase: any FindReleaseUseCase { get }
    var linkReleaseUseCase: any LinkReleaseUseCase { get }
    var fetchArtistAlbumsUseCase: any FetchArtistAlbumsUseCase { get }
    /// 디깅에서 찾은 발매의 수록곡. 기록 화면의 수록곡 조회와 출처가 다르다.
    var fetchReleaseTracksUseCase: any FetchAlbumTracksUseCase { get }
    var searchSampleSourceUseCase: any SearchSampleSourceUseCase { get }
    /// 장르 지도에서 고른 세부장르의 발매(MAP-002).
    var fetchGenreReleasesUseCase: any FetchGenreReleasesUseCase { get }
    var fetchCrateUseCase: any FetchCrateUseCase { get }
    var addCrateItemUseCase: any AddCrateItemUseCase { get }
    var audioPreviewPlayer: any AudioPreviewPlayer { get }
}
