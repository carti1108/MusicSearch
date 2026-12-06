import SharedCommonDomain

/// 장르 크레이트 API(`GET /api/v1/genres/{id}/crate`). 구현은 Infrastructure가 한다.
@MainActor
public protocol CrateRemoteDataSource: AnyObject {
    func crate(genreID: String, app: MusicApp) async throws(BackendError) -> CrateBody
}
