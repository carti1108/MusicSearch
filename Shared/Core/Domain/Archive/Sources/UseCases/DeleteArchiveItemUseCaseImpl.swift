public struct DeleteArchiveItemUseCaseImpl: DeleteArchiveItemUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    public func execute(id: ArchiveItemID) async throws {
        try await repository.delete(id: id)
    }
}
