import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedGenreMapDomain
import SharedGenreMapTesting
import Testing

private func node(_ id: String, neighbors: [String] = []) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: neighbors)
}

private let nodes = [node("shoegaze", neighbors: ["dream-pop"]), node("dream-pop"), node("jazz")]

@MainActor
struct FetchGenreMapSnapshotUseCaseTests {
    private func makeUseCase(
        map: Result<[GenreMapNode], BackendError> = .success(nodes),
        repository: any ArchiveRepository
    ) -> FetchGenreMapSnapshotUseCaseImpl {
        FetchGenreMapSnapshotUseCaseImpl(
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(
                repository: FakeGenreMapRepository(genreMap: map), cache: InMemoryGenreMapCache(), bundledNodes: []
            ),
            archiveRepository: repository,
            classifyGenreMapUseCase: ClassifyGenreMapUseCaseImpl()
        )
    }

    @Test func 아카이브항목이있을때_불러오면_항목기준위계와항목을함께돌려주는지() async throws {
        // given
        let items = [makeItem(id: "1", genreIDs: ["shoegaze"])]
        let useCase = makeUseCase(repository: InMemoryArchiveRepository(items: items))

        // when
        let snapshot = try await useCase.execute()

        // then
        #expect(snapshot.items == items)
        #expect(snapshot.tiers.tier(of: "shoegaze") == .mine(itemCount: 1, anchorCount: 0))
        #expect(snapshot.tiers.tier(of: "dream-pop") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
        #expect(snapshot.tiers.tier(of: "jazz") == .distant)
    }

    @Test func 장르맵을불러오지못했을때_불러오면_오류를던지는지() async {
        // given
        let useCase = makeUseCase(map: .failure(.invalidRequest(message: "m")), repository: InMemoryArchiveRepository())

        // when / then
        await #expect(throws: BackendError.self) { try await useCase.execute() }
    }

    @Test func 장르의항목을물으면_그장르항목만청취일최신순으로돌려주는지() {
        // given
        let old = makeItem(id: "old", genreIDs: ["shoegaze"], listenDate: utc(2024, 1, 1))
        let new = makeItem(id: "new", genreIDs: ["shoegaze"], listenDate: utc(2025, 1, 1))
        let other = makeItem(id: "other", genreIDs: ["jazz"])
        let snapshot = GenreMapSnapshot(
            tiers: ClassifyGenreMapUseCaseImpl().execute(nodes: nodes, items: [old, new, other]),
            items: [old, new, other]
        )

        // when
        let items = snapshot.items(inGenre: "shoegaze")

        // then
        #expect(items.map(\.id) == [ArchiveItemID("new"), ArchiveItemID("old")])
    }
}
