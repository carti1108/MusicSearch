import SharedArchiveData

/// 메모리 크레이트 저장소. 담은 순서를 유지한다. `failure`를 주면 모든 호출이 그 오류로 실패한다.
public actor InMemoryCrateLocalDataSource: CrateLocalDataSource {
    public private(set) var records: [CrateItemRecordDTO]
    private let failure: LocalDataSourceError?

    public init(records: [CrateItemRecordDTO] = [], failure: LocalDataSourceError? = nil) {
        self.records = records
        self.failure = failure
    }

    public func fetchItems() async throws(LocalDataSourceError) -> [CrateItemRecordDTO] {
        if let failure { throw failure }
        return records
    }

    public func add(_ item: CrateItemRecordDTO) async throws(LocalDataSourceError) {
        if let failure { throw failure }
        guard !records.contains(where: { $0.id == item.id }) else { throw .duplicateID(item.id) }
        records.append(item)
    }

    public func remove(id: String) async throws(LocalDataSourceError) {
        if let failure { throw failure }
        guard let index = records.firstIndex(where: { $0.id == id }) else { throw .recordNotFound(id) }
        records.remove(at: index)
    }
}
