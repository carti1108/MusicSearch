import SharedCommonDomain

/// 장르 맵 API(`GET /api/v1/genres/map`). 구현은 Infrastructure가 한다.
@MainActor
public protocol GenreMapRemoteDataSource: AnyObject {
    func genreMap() async throws(BackendError) -> GenreMapBody
}
