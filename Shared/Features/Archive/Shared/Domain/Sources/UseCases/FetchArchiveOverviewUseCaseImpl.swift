public struct FetchArchiveOverviewUseCaseImpl: FetchArchiveOverviewUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    public func execute() async throws -> ArchiveOverview {
        ArchiveOverview(items: try await repository.fetchItems())
    }
}
