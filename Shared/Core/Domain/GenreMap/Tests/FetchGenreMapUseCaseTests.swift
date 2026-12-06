import SharedCommonDomain
import SharedGenreMapDomain
import SharedGenreMapTesting
import Testing

private func node(_ id: String) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: [])
}

@MainActor
struct FetchGenreMapUseCaseTests {
    @Test func 서버가맵을돌려줄때_불러오면_캐시에저장하고출처가server인지() async throws {
        // given
        let repository = FakeGenreMapRepository(genreMap: .success([node("a")]))
        let cache = InMemoryGenreMapCache()
        let useCase = FetchGenreMapUseCaseImpl(repository: repository, cache: cache, bundledNodes: [node("bundled")])

        // when
        let loaded = try await useCase.execute()

        // then
        #expect(loaded == LoadedGenreMap(nodes: [node("a")], source: .server))
        #expect(await cache.cachedNodes() == [node("a")])
    }

    @Test(arguments: [
        BackendError.unreachable,
        BackendError.tracksUnavailable(message: "m"),
        BackendError.internalError(message: "m"),
    ])
    func 연결실패나5xx이고캐시가있을때_불러오면_마지막캐시를쓰는지(error: BackendError) async throws {
        // given
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(error)),
            cache: InMemoryGenreMapCache(nodes: [node("cached")]),
            bundledNodes: [node("bundled")]
        )

        // when / then
        #expect(try await useCase.execute() == LoadedGenreMap(nodes: [node("cached")], source: .cache))
    }

    @Test func 서버가실패하고캐시도없을때_불러오면_내장데이터를쓰는지() async throws {
        // given
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(.unreachable)),
            cache: InMemoryGenreMapCache(),
            bundledNodes: [node("bundled")]
        )

        // when / then
        #expect(try await useCase.execute() == LoadedGenreMap(nodes: [node("bundled")], source: .bundled))
    }

    @Test func 캐시도내장데이터도없을때_불러오면_원래오류를던지는지() async {
        // given
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(.unreachable)),
            cache: InMemoryGenreMapCache(),
            bundledNodes: []
        )

        // when / then
        await #expect(throws: BackendError.unreachable) { try await useCase.execute() }
    }

    @Test(arguments: [
        BackendError.cancelled,
        BackendError.invalidRequest(message: "m"),
        BackendError.notFound(message: "m"),
        BackendError.malformedResponse,
    ])
    func 취소나4xx나깨진응답일때_불러오면_폴백하지않고오류를던지는지(error: BackendError) async {
        // given
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(error)),
            cache: InMemoryGenreMapCache(nodes: [node("cached")]),
            bundledNodes: [node("bundled")]
        )

        // when / then
        await #expect(throws: error) { try await useCase.execute() }
    }
}
