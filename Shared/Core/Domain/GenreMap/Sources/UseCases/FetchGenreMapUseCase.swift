import SharedCommonDomain

/// 장르 맵을 서버 → 마지막 캐시 → 앱 내장 데이터 순으로 가져온다(MAP-001).
@MainActor
public protocol FetchGenreMapUseCase: AnyObject {
    func execute() async throws(BackendError) -> LoadedGenreMap
}
