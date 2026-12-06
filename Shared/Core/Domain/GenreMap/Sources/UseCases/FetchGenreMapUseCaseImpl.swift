import SharedCommonDomain

@MainActor
public final class FetchGenreMapUseCaseImpl: FetchGenreMapUseCase {
    private let repository: any GenreMapRepository
    private let cache: any GenreMapCache
    private let bundledNodes: [GenreMapNode]

    public init(repository: any GenreMapRepository, cache: any GenreMapCache, bundledNodes: [GenreMapNode]) {
        self.repository = repository
        self.cache = cache
        self.bundledNodes = bundledNodes
    }

    /// 서버 쪽 실패(연결 실패, 5xx)일 때만 캐시·내장 데이터로 대신한다. 대신할 데이터가 없으면 원래 오류를 던진다.
    public func execute() async throws(BackendError) -> LoadedGenreMap {
        do {
            let nodes = try await repository.genreMap()
            await cache.store(nodes)
            return LoadedGenreMap(nodes: nodes, source: .server)
        } catch {
            guard error.isServerSideFailure else { throw error }
            if let cached = await cache.cachedNodes(), !cached.isEmpty {
                return LoadedGenreMap(nodes: cached, source: .cache)
            }
            guard !bundledNodes.isEmpty else { throw error }
            return LoadedGenreMap(nodes: bundledNodes, source: .bundled)
        }
    }
}
