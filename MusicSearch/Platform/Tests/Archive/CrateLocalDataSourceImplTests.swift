import Foundation
import IOSPlatform
import SharedArchiveData
import SwiftData
import Testing

private let itemID = "0D5C9A1E-3E6B-4C55-9A0B-1B2C3D4E5F60"

private func makeRecord(id: String = itemID, title: String = "Creep") -> CrateItemRecordDTO {
    CrateItemRecordDTO(
        id: id,
        title: title,
        artist: "Radiohead",
        albumTitle: "Pablo Honey",
        artworkURL: "https://example.com/a.jpg",
        releaseDay: 8_453,
        platformIDs: ["itunes": "1"],
        discoveryOriginTitle: "Alison",
        discoveryOriginArtist: "Slowdive",
        discoveryClue: "프로듀서 Chris Hufford",
        addedAtSince1970: 1_775_000_000
    )
}

/// SwiftData 크레이트 저장소(DIG-004, #118).
final class CrateLocalDataSourceImplTests {
    private let container: ModelContainer
    private let local: CrateLocalDataSourceImpl

    init() throws {
        container = try ArchiveModelContainer.make(inMemory: true)
        local = CrateLocalDataSourceImpl(modelContainer: container)
    }

    @Test func 빈크레이트일때_곡을담으면_모든필드를그대로읽는지() async throws {
        // given
        let record = makeRecord()

        // when
        try await local.add(record)

        // then
        #expect(try await local.fetchItems() == [record])
    }

    @Test func 앨범과커버와발매일이없는곡일때_담으면_없는값그대로읽는지() async throws {
        // given
        let record = CrateItemRecordDTO(
            id: itemID, title: "Creep", artist: "Radiohead",
            discoveryOriginTitle: "Alison", discoveryOriginArtist: "Slowdive", discoveryClue: "프로듀서 Chris Hufford",
            addedAtSince1970: 0
        )

        // when
        try await local.add(record)

        // then
        #expect(try await local.fetchItems() == [record])
    }

    @Test func 크레이트에곡이있을때_아카이브를불러오면_기록에섞이지않는지() async throws {
        // given
        try await local.add(makeRecord())

        // when
        let records = try await ArchiveLocalDataSourceImpl(modelContainer: container).fetchItems()

        // then
        #expect(records.isEmpty)
    }

    @Test func 같은ID가있을때_담으면_중복오류를던지는지() async throws {
        // given
        try await local.add(makeRecord())

        // when / then
        await #expect(throws: LocalDataSourceError.duplicateID(itemID)) {
            try await self.local.add(makeRecord())
        }
    }

    @Test func 담은곡이둘일때_하나를빼면_나머지만남는지() async throws {
        // given
        let kept = makeRecord(id: "9A1B2C3D-0000-4000-8000-000000000000", title: "High and Dry")
        try await local.add(makeRecord())
        try await local.add(kept)

        // when
        try await local.remove(id: itemID)

        // then
        #expect(try await local.fetchItems() == [kept])
    }

    @Test func 없는ID일때_빼면_없음오류를던지는지() async throws {
        // given / when / then
        await #expect(throws: LocalDataSourceError.recordNotFound(itemID)) {
            try await self.local.remove(id: itemID)
        }
    }

    @Test func UUID가아닌ID일때_담으면_잘못된ID오류를던지는지() async throws {
        // given
        let record = makeRecord(id: "not-a-uuid")

        // when / then
        await #expect(throws: LocalDataSourceError.invalidID("not-a-uuid")) {
            try await self.local.add(record)
        }
    }

    @Test func 쓸수없는저장소일때_담으면_저장소오류를던지는지() async throws {
        // given
        let store = try await ReadOnlyStore()
        let local = CrateLocalDataSourceImpl(modelContainer: store.container)

        // when / then
        await #expect(throws: LocalDataSourceError.storageFailed) {
            try await local.add(makeRecord())
        }
    }
}
