import Foundation
import SharedArchiveDomain
import SharedCommonDomain
import SwiftData

/// iOS 저장소의 ID는 UUID다. UUID로 읽을 수 없는 ID는 크레이트에 담지 않는다.
public enum CrateStoreError: Error, Equatable, Sendable {
    case invalidID(CrateItemID)
}

/// Shared 크레이트 저장소 포트의 SwiftData 구현(DIG-004). `ModelContext`는 이 actor 안에서만 쓴다.
@ModelActor
public actor CrateRepositoryImpl: CrateRepository {
    public func fetchItems() async throws -> [CrateItem] {
        try modelContext.fetch(FetchDescriptor<CrateRecord>()).map(\.crateItem)
    }

    public func add(_ item: CrateItem) async throws {
        let uuid = try uuid(of: item.id)
        guard try record(uuid) == nil else { throw CrateRepositoryError.duplicateID(item.id) }
        modelContext.insert(CrateRecord(id: uuid, item: item))
        try modelContext.save()
    }

    public func remove(id: CrateItemID) async throws {
        guard let record = try record(uuid(of: id)) else { throw CrateRepositoryError.itemNotFound(id) }
        modelContext.delete(record)
        try modelContext.save()
    }

    private func uuid(of id: CrateItemID) throws -> UUID {
        guard let uuid = UUID(uuidString: id.rawValue) else { throw CrateStoreError.invalidID(id) }
        return uuid
    }

    private func record(_ uuid: UUID) throws -> CrateRecord? {
        var descriptor = FetchDescriptor<CrateRecord>(predicate: #Predicate { $0.id == uuid })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
}

private extension CrateRecord {
    convenience init(id: UUID, item: CrateItem) {
        self.init(
            id: id,
            title: item.track.title,
            artist: item.track.artist,
            albumTitle: item.track.albumTitle,
            artworkURL: item.track.artworkURL,
            releaseDay: item.track.releaseDate?.daysSince1970,
            platformIDs: item.track.platformIDs,
            discoveryOriginTitle: item.discoveryPath.originTitle,
            discoveryOriginArtist: item.discoveryPath.originArtist,
            discoveryClue: item.discoveryPath.clue,
            addedAt: item.addedAt.date
        )
    }

    var crateItem: CrateItem {
        CrateItem(
            id: CrateItemID(id.uuidString),
            track: CrateTrack(
                title: title,
                artist: artist,
                albumTitle: albumTitle,
                artworkURL: artworkURL,
                releaseDate: releaseDay.map(CivilDate.init(daysSince1970:)),
                platformIDs: platformIDs
            ),
            discoveryPath: DiscoveryPath(originTitle: discoveryOriginTitle, originArtist: discoveryOriginArtist, clue: discoveryClue),
            addedAt: Timestamp(date: addedAt)
        )
    }
}
