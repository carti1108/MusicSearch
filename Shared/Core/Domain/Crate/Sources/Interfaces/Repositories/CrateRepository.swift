import SharedCommonDomain

/// 백엔드 세부장르 크레이트 API의 포트(MAP-002).
@MainActor
public protocol CrateRepository: AnyObject {
    func crate(genreID: String, app: MusicApp) async throws(BackendError) -> GenreCrate
}
