import SharedArchiveDomain

public struct ArchiveRepositoryImpl: ArchiveRepository {
    private let local: any ArchiveLocalDataSource

    public init(local: any ArchiveLocalDataSource) {
        self.local = local
    }

    public func fetchItems() async throws(ArchiveRepositoryError) -> [ArchiveItem] {
        do {
            return try await local.fetchItems().map(\.domain)
        } catch {
            throw ArchiveRepositoryError(error)
        }
    }

    public func add(_ item: ArchiveItem) async throws(ArchiveRepositoryError) {
        do {
            try await local.add(ArchiveItemRecordDTO(item))
        } catch {
            throw ArchiveRepositoryError(error)
        }
    }

    public func update(_ item: ArchiveItem) async throws(ArchiveRepositoryError) {
        do {
            try await local.update(ArchiveItemRecordDTO(item))
        } catch {
            throw ArchiveRepositoryError(error)
        }
    }

    public func delete(id: ArchiveItemID) async throws(ArchiveRepositoryError) {
        do {
            try await local.delete(id: id.rawValue)
        } catch {
            throw ArchiveRepositoryError(error)
        }
    }
}

private extension ArchiveRepositoryError {
    init(_ error: LocalDataSourceError) {
        self = switch error {
        case .recordNotFound(let id): .itemNotFound(ArchiveItemID(id))
        case .duplicateID(let id): .duplicateID(ArchiveItemID(id))
        case .invalidID(let id): .invalidID(ArchiveItemID(id))
        case .storageFailed: .storageFailed
        }
    }
}
