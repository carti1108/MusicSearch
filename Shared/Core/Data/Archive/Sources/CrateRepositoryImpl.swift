import SharedArchiveDomain

public struct CrateRepositoryImpl: CrateRepository {
    private let local: any CrateLocalDataSource

    public init(local: any CrateLocalDataSource) {
        self.local = local
    }

    public func fetchItems() async throws(CrateRepositoryError) -> [CrateItem] {
        do {
            return try await local.fetchItems().map(\.domain)
        } catch {
            throw CrateRepositoryError(error)
        }
    }

    public func add(_ item: CrateItem) async throws(CrateRepositoryError) {
        do {
            try await local.add(CrateItemRecordDTO(item))
        } catch {
            throw CrateRepositoryError(error)
        }
    }

    public func remove(id: CrateItemID) async throws(CrateRepositoryError) {
        do {
            try await local.remove(id: id.rawValue)
        } catch {
            throw CrateRepositoryError(error)
        }
    }
}

private extension CrateRepositoryError {
    init(_ error: LocalDataSourceError) {
        self = switch error {
        case .recordNotFound(let id): .itemNotFound(CrateItemID(id))
        case .duplicateID(let id): .duplicateID(CrateItemID(id))
        case .invalidID(let id): .invalidID(CrateItemID(id))
        case .storageFailed: .storageFailed
        }
    }
}
