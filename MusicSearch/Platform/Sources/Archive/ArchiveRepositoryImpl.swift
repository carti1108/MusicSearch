import Foundation
import SharedArchiveDomain
import SwiftData

/// iOS 저장소의 ID는 UUID다(ARC-003). UUID로 읽을 수 없는 ID는 저장하지 않는다.
public enum ArchiveStoreError: Error, Equatable, Sendable {
    case invalidID(ArchiveItemID)
}

/// Shared 아카이브 저장소 포트의 SwiftData 구현. `ModelContext`는 이 actor 안에서만 쓴다.
@ModelActor
public actor ArchiveRepositoryImpl: ArchiveRepository {
    public func fetchItems() async throws -> [ArchiveItem] {
        let descriptor = FetchDescriptor<ArchiveRecord>(sortBy: [SortDescriptor(\.listenDate, order: .reverse)])
        return try modelContext.fetch(descriptor).map(\.archiveItem)
    }

    public func add(_ item: ArchiveItem) async throws {
        let uuid = try uuid(of: item.id)
        guard try record(uuid) == nil else { throw ArchiveRepositoryError.duplicateID(item.id) }
        let record = ArchiveRecord(
            id: uuid,
            title: item.title,
            artist: item.artist,
            label: item.label,
            listenDate: item.listenDate.date,
            rating: item.rating
        )
        record.apply(item)
        modelContext.insert(record)
        try modelContext.save()
    }

    public func update(_ item: ArchiveItem) async throws {
        guard let record = try record(uuid(of: item.id)) else { throw ArchiveRepositoryError.itemNotFound(item.id) }
        record.apply(item)
        try modelContext.save()
    }

    public func delete(id: ArchiveItemID) async throws {
        guard let record = try record(uuid(of: id)) else { throw ArchiveRepositoryError.itemNotFound(id) }
        modelContext.delete(record)
        try modelContext.save()
    }

    private func uuid(of id: ArchiveItemID) throws -> UUID {
        guard let uuid = UUID(uuidString: id.rawValue) else { throw ArchiveStoreError.invalidID(id) }
        return uuid
    }

    private func record(_ uuid: UUID) throws -> ArchiveRecord? {
        var descriptor = FetchDescriptor<ArchiveRecord>(predicate: #Predicate { $0.id == uuid })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
}
