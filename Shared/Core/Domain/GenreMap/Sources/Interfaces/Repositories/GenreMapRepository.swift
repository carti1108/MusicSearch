import SharedCommonDomain

/// 백엔드 장르 맵 API의 포트(MAP-001).
@MainActor
public protocol GenreMapRepository: AnyObject {
    func genreMap() async throws(BackendError) -> [GenreMapNode]
}
