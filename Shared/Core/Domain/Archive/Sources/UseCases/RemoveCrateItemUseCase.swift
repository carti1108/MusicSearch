/// 크레이트에서 곡을 직접 뺀다(DIG-004-C).
public protocol RemoveCrateItemUseCase: Sendable {
    func execute(id: CrateItemID) async throws
}

public struct RemoveCrateItemUseCaseImpl: RemoveCrateItemUseCase {
    private let repository: any CrateRepository

    public init(repository: any CrateRepository) {
        self.repository = repository
    }

    public func execute(id: CrateItemID) async throws {
        try await repository.remove(id: id)
    }
}
