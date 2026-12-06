import SharedArchiveDomain

@MainActor
public final class FetchGenreMapSnapshotUseCaseImpl: FetchGenreMapSnapshotUseCase {
    private let fetchGenreMapUseCase: any FetchGenreMapUseCase
    private let archiveRepository: any ArchiveRepository
    private let classifyGenreMapUseCase: any ClassifyGenreMapUseCase

    public init(
        fetchGenreMapUseCase: any FetchGenreMapUseCase,
        archiveRepository: any ArchiveRepository,
        classifyGenreMapUseCase: any ClassifyGenreMapUseCase
    ) {
        self.fetchGenreMapUseCase = fetchGenreMapUseCase
        self.archiveRepository = archiveRepository
        self.classifyGenreMapUseCase = classifyGenreMapUseCase
    }

    public func execute() async throws -> GenreMapSnapshot {
        let map = try await fetchGenreMapUseCase.execute()
        let items = try await archiveRepository.fetchItems()
        return GenreMapSnapshot(tiers: classifyGenreMapUseCase.execute(nodes: map.nodes, items: items), items: items)
    }
}
