import SharedArchiveData

/// 메모리 아카이브 저장소. 넣은 순서를 유지한다. `failure`를 주면 모든 호출이 그 오류로 실패한다.
public actor InMemoryArchiveLocalDataSource: ArchiveLocalDataSource {
    public private(set) var records: [ArchiveItemRecordDTO]
    private let failure: LocalDataSourceError?

    public init(records: [ArchiveItemRecordDTO] = [], failure: LocalDataSourceError? = nil) {
        self.records = records
        self.failure = failure
    }

    public func fetchItems() async throws(LocalDataSourceError) -> [ArchiveItemRecordDTO] {
        if let failure { throw failure }
        return records
    }

    public func add(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError) {
        if let failure { throw failure }
        guard !records.contains(where: { $0.id == item.id }) else { throw .duplicateID(item.id) }
        records.append(item)
    }

    public func update(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError) {
        records[try index(of: item.id)] = item
    }

    public func delete(id: String) async throws(LocalDataSourceError) {
        records.remove(at: try index(of: id))
    }

    private func index(of id: String) throws(LocalDataSourceError) -> Int {
        if let failure { throw failure }
        guard let index = records.firstIndex(where: { $0.id == id }) else { throw .recordNotFound(id) }
        return index
    }
}
