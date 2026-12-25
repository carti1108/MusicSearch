import Foundation
import SharedArchiveData
import SwiftData

/// 아카이브 기록의 SwiftData 저장소. `ModelContext`와 `@Model` 객체는 이 actor 안에서만 쓰고, 밖으로는 DTO만 내보낸다.
@ModelActor
public actor ArchiveLocalDataSourceImpl: ArchiveLocalDataSource {
    public func fetchItems() async throws(LocalDataSourceError) -> [ArchiveItemRecordDTO] {
        let descriptor = FetchDescriptor<ArchiveRecord>(sortBy: [SortDescriptor(\.listenDate, order: .reverse)])
        return try modelContext.fetchRecords(descriptor).map(\.dto)
    }

    public func add(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError) {
        let uuid = try UUID(recordID: item.id)
        guard try record(uuid) == nil else { throw .duplicateID(item.id) }
        let record = ArchiveRecord(
            id: uuid,
            title: item.title,
            artist: item.artist,
            label: item.label,
            listenDate: Date(timeIntervalSince1970: item.listenDateSince1970),
            rating: item.rating
        )
        record.apply(item)
        modelContext.insert(record)
        try modelContext.saveRecords()
    }

    public func update(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError) {
        guard let record = try record(UUID(recordID: item.id)) else { throw .recordNotFound(item.id) }
        record.apply(item)
        try modelContext.saveRecords()
    }

    public func delete(id: String) async throws(LocalDataSourceError) {
        guard let record = try record(UUID(recordID: id)) else { throw .recordNotFound(id) }
        modelContext.delete(record)
        try modelContext.saveRecords()
    }

    private func record(_ uuid: UUID) throws(LocalDataSourceError) -> ArchiveRecord? {
        var descriptor = FetchDescriptor<ArchiveRecord>(predicate: #Predicate { $0.id == uuid })
        descriptor.fetchLimit = 1
        return try modelContext.fetchRecords(descriptor).first
    }
}
