import Foundation
import IOSPlatform
import SharedArchiveData
import SwiftData
import Testing

private let itemID = "0D5C9A1E-3E6B-4C55-9A0B-1B2C3D4E5F60"

private func makeRecord(
    id: String = itemID,
    title: String = "Alison",
    kind: String = "track",
    listenDate: Double = 1_775_000_000
) -> ArchiveItemRecordDTO {
    ArchiveItemRecordDTO(
        id: id,
        kind: kind,
        title: title,
        artist: "Slowdive",
        genreIDs: ["shoegaze", "dream-pop"],
        tags: ["새벽"],
        rating: 4.5,
        memo: "인트로",
        listenDateSince1970: listenDate,
        releaseDateSince1970: 738_000_000,
        albumID: "6F9619FF-8B86-D011-B42D-00C04FC964FF",
        highlightTrackTitles: ["Souvlaki Space Station"],
        platformIDs: ["spotify": "abc", "itunes.release": "55"],
        artworkURL: "https://example.com/a.jpg",
        coverImage: [1, 2, 3],
        label: "Creation",
        albumTitle: "Souvlaki",
        distributor: "Sony",
        albumType: "album",
        checkIDs: ["intro", "untilEnd"],
        sampleArtist: "James Brown",
        sampleTitle: "Funky Drummer",
        discoveryOriginTitle: "Creep",
        discoveryOriginArtist: "Radiohead",
        discoveryClue: "프로듀서 Chris Hufford"
    )
}

/// SwiftData 아카이브 저장소(ARC-001~003, ARC-019, #43).
final class ArchiveLocalDataSourceImplTests {
    private let local: ArchiveLocalDataSourceImpl

    init() throws {
        local = ArchiveLocalDataSourceImpl(modelContainer: try ArchiveModelContainer.make(inMemory: true))
    }

    @Test func 빈저장소일때_기록을추가하면_모든필드를그대로읽는지() async throws {
        // given
        let record = makeRecord()

        // when
        try await local.add(record)

        // then
        #expect(try await local.fetchItems() == [record])
    }

    @Test func 들은날이다른기록이있을때_불러오면_최근에들은순인지() async throws {
        // given
        let old = makeRecord(id: "9A1B2C3D-0000-4000-8000-000000000000", listenDate: 1)
        let recent = makeRecord(listenDate: 2)
        try await local.add(old)
        try await local.add(recent)

        // when
        let records = try await local.fetchItems()

        // then
        #expect(records == [recent, old])
    }

    @Test func 같은ID가있을때_추가하면_중복오류를던지는지() async throws {
        // given
        try await local.add(makeRecord())

        // when / then
        await #expect(throws: LocalDataSourceError.duplicateID(itemID)) {
            try await self.local.add(makeRecord())
        }
    }

    @Test func 기록이있을때_수정하면_바뀐값을읽는지() async throws {
        // given
        try await local.add(makeRecord())
        let edited = makeRecord(title: "Souvlaki Space Station", kind: "album")

        // when
        try await local.update(edited)

        // then
        #expect(try await local.fetchItems() == [edited])
    }

    @Test func 모든값이있는기록일때_없을수있는값을비워수정하면_없는값으로읽는지() async throws {
        // given
        try await local.add(makeRecord())
        let edited = ArchiveItemRecordDTO(
            id: itemID, kind: "track", title: "Alison", artist: "Slowdive", rating: 4, listenDateSince1970: 0
        )

        // when
        try await local.update(edited)

        // then
        #expect(try await local.fetchItems() == [edited])
    }

    @Test func 없는ID일때_수정하면_없음오류를던지는지() async throws {
        // given
        let record = makeRecord()

        // when / then
        await #expect(throws: LocalDataSourceError.recordNotFound(itemID)) {
            try await self.local.update(record)
        }
    }

    @Test func 기록이있을때_삭제하면_목록에서빠지는지() async throws {
        // given
        try await local.add(makeRecord())

        // when
        try await local.delete(id: itemID)

        // then
        #expect(try await local.fetchItems().isEmpty)
    }

    @Test func 없는ID일때_삭제하면_없음오류를던지는지() async throws {
        // given
        let id = "9A1B2C3D-0000-4000-8000-000000000000"

        // when / then
        await #expect(throws: LocalDataSourceError.recordNotFound(id)) {
            try await self.local.delete(id: id)
        }
    }

    @Test func UUID가아닌ID일때_추가하면_잘못된ID오류를던지는지() async throws {
        // given
        let record = makeRecord(id: "not-a-uuid")

        // when / then
        await #expect(throws: LocalDataSourceError.invalidID("not-a-uuid")) {
            try await self.local.add(record)
        }
    }
}

/// 저장소 파일에 쓸 수 없을 때. SwiftData 오류 대신 저장소 계약의 오류를 던진다.
final class ArchiveLocalDataSourceImplReadOnlyTests {
    private let store: ReadOnlyStore
    private let local: ArchiveLocalDataSourceImpl

    init() async throws {
        store = try await ReadOnlyStore()
        local = ArchiveLocalDataSourceImpl(modelContainer: store.container)
    }

    @Test func 쓸수없는저장소일때_추가하면_저장소오류를던지는지() async throws {
        // given
        let record = makeRecord()

        // when / then
        await #expect(throws: LocalDataSourceError.storageFailed) {
            try await self.local.add(record)
        }
    }

    @Test func 추가에실패했을때_불러오면_실패한기록이섞이지않는지() async throws {
        // given
        try? await local.add(makeRecord())

        // when
        let records = try await local.fetchItems()

        // then
        #expect(records.isEmpty)
    }
}

/// 기록이 담긴 저장소에 쓸 수 없을 때. 저장하지 못한 수정·삭제는 되돌린다.
final class ArchiveLocalDataSourceImplRollbackTests {
    private let store: ReadOnlyStore
    private let local: ArchiveLocalDataSourceImpl

    init() async throws {
        store = try await ReadOnlyStore(records: [makeRecord()])
        local = ArchiveLocalDataSourceImpl(modelContainer: store.container)
    }

    @Test func 기록이있을때_수정을저장하지못하면_원래값이그대로남는지() async throws {
        // given
        let edited = makeRecord(title: "Souvlaki Space Station", kind: "album")

        // when
        await #expect(throws: LocalDataSourceError.storageFailed) { try await self.local.update(edited) }

        // then
        #expect(try await local.fetchItems() == [makeRecord()])
    }

    @Test func 기록이있을때_삭제를저장하지못하면_기록이그대로남는지() async throws {
        // given
        let id = itemID

        // when
        await #expect(throws: LocalDataSourceError.storageFailed) { try await self.local.delete(id: id) }

        // then
        #expect(try await local.fetchItems() == [makeRecord()])
    }
}
