import SharedCommonDomain

/// 세부장르 크레이트를 사용자가 고른 음악 앱 기준으로 가져온다(MAP-002, SET-002).
@MainActor
public protocol FetchGenreCrateUseCase: AnyObject {
    func execute(genreID: String) async throws(BackendError) -> GenreCrate
}
