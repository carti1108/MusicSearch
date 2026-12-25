import SharedArchiveDomain

/// 메모리 크레이트. 담은 순서를 유지한다.
public actor InMemoryCrateRepository: CrateRepository {
    private var items: [CrateItem]

    public init(items: [CrateItem] = []) {
        self.items = items
    }

    public func fetchItems() async throws(CrateRepositoryError) -> [CrateItem] { items }

    public func add(_ item: CrateItem) async throws(CrateRepositoryError) {
        guard !items.contains(where: { $0.id == item.id }) else {
            throw CrateRepositoryError.duplicateID(item.id)
        }
        items.append(item)
    }

    public func remove(id: CrateItemID) async throws(CrateRepositoryError) {
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            throw CrateRepositoryError.itemNotFound(id)
        }
        items.remove(at: index)
    }
}
