import SharedArchiveDomain

/// 메모리 저장소. 저장 순서를 유지한다.
public actor InMemoryArchiveRepository: ArchiveRepository {
    private var items: [ArchiveItem]

    public init(items: [ArchiveItem] = []) {
        self.items = items
    }

    public func fetchItems() async throws(ArchiveRepositoryError) -> [ArchiveItem] { items }

    public func add(_ item: ArchiveItem) async throws(ArchiveRepositoryError) {
        guard !items.contains(where: { $0.id == item.id }) else {
            throw ArchiveRepositoryError.duplicateID(item.id)
        }
        items.append(item)
    }

    public func update(_ item: ArchiveItem) async throws(ArchiveRepositoryError) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else {
            throw ArchiveRepositoryError.itemNotFound(item.id)
        }
        items[index] = item
    }

    public func delete(id: ArchiveItemID) async throws(ArchiveRepositoryError) {
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            throw ArchiveRepositoryError.itemNotFound(id)
        }
        items.remove(at: index)
    }
}
