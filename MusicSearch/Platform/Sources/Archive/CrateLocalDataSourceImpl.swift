import Foundation
import SharedArchiveData
import SwiftData

/// 크레이트의 SwiftData 저장소(DIG-004). `ModelContext`와 `@Model` 객체는 이 actor 안에서만 쓰고, 밖으로는 DTO만 내보낸다.
@ModelActor
public actor CrateLocalDataSourceImpl: CrateLocalDataSource {
    public func fetchItems() async throws(LocalDataSourceError) -> [CrateItemRecordDTO] {
        try modelContext.fetchRecords(FetchDescriptor<CrateRecord>()).map(\.dto)
    }

    public func add(_ item: CrateItemRecordDTO) async throws(LocalDataSourceError) {
        let uuid = try UUID(recordID: item.id)
        guard try record(uuid) == nil else { throw .duplicateID(item.id) }
        modelContext.insert(CrateRecord(id: uuid, dto: item))
        try modelContext.saveRecords()
    }

    public func remove(id: String) async throws(LocalDataSourceError) {
        guard let record = try record(UUID(recordID: id)) else { throw .recordNotFound(id) }
        modelContext.delete(record)
        try modelContext.saveRecords()
    }

    private func record(_ uuid: UUID) throws(LocalDataSourceError) -> CrateRecord? {
        var descriptor = FetchDescriptor<CrateRecord>(predicate: #Predicate { $0.id == uuid })
        descriptor.fetchLimit = 1
        return try modelContext.fetchRecords(descriptor).first
    }
}
