public struct FetchArchiveTagsUseCaseImpl: FetchArchiveTagsUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [ArchiveTagCount] {
        ArchiveTag.counts(in: try await repository.fetchItems())
    }
}
