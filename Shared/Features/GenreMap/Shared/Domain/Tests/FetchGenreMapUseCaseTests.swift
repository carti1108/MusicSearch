import SharedDomain
import SharedGenreMapDomain
import SharedGenreMapTesting
import Testing

private func node(_ id: String) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: [])
}

@MainActor
@Suite("FetchGenreMapUseCase")
struct FetchGenreMapUseCaseTests {
    @Test("서버에서 받으면 캐시에 저장하고 출처는 server다")
    func loadsFromServerAndCaches() async throws {
        // Given
        let repository = FakeGenreMapRepository(genreMap: .success([node("a")]))
        let cache = InMemoryGenreMapCache()
        let useCase = FetchGenreMapUseCaseImpl(repository: repository, cache: cache, bundledNodes: [node("bundled")])

        // When
        let loaded = try await useCase.execute()

        // Then
        #expect(loaded == LoadedGenreMap(nodes: [node("a")], source: .server))
        #expect(await cache.cachedNodes() == [node("a")])
    }

    @Test("연결 실패·5xx면 마지막 캐시를 쓴다", arguments: [
        BackendError.unreachable,
        BackendError.tracksUnavailable(message: "m"),
        BackendError.internalError(message: "m"),
    ])
    func fallsBackToCache(error: BackendError) async throws {
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(error)),
            cache: InMemoryGenreMapCache(nodes: [node("cached")]),
            bundledNodes: [node("bundled")]
        )
        #expect(try await useCase.execute() == LoadedGenreMap(nodes: [node("cached")], source: .cache))
    }

    @Test("캐시도 없으면 내장 데이터를 쓴다")
    func fallsBackToBundled() async throws {
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(.unreachable)),
            cache: InMemoryGenreMapCache(),
            bundledNodes: [node("bundled")]
        )
        #expect(try await useCase.execute() == LoadedGenreMap(nodes: [node("bundled")], source: .bundled))
    }

    @Test("캐시도 내장 데이터도 없으면 원래 오류를 던진다")
    func throwsWhenNothingToFallBackTo() async {
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(.unreachable)),
            cache: InMemoryGenreMapCache(),
            bundledNodes: []
        )
        await #expect(throws: BackendError.unreachable) { try await useCase.execute() }
    }

    @Test("취소·4xx·깨진 응답은 폴백하지 않는다", arguments: [
        BackendError.cancelled,
        BackendError.invalidRequest(message: "m"),
        BackendError.notFound(message: "m"),
        BackendError.malformedResponse,
    ])
    func doesNotFallBack(error: BackendError) async {
        let useCase = FetchGenreMapUseCaseImpl(
            repository: FakeGenreMapRepository(genreMap: .failure(error)),
            cache: InMemoryGenreMapCache(nodes: [node("cached")]),
            bundledNodes: [node("bundled")]
        )
        await #expect(throws: error) { try await useCase.execute() }
    }
}
