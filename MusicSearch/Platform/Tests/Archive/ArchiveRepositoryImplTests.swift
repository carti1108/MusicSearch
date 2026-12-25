import Foundation
import IOSPlatform
import SharedArchiveDomain
import SharedCommonDomain
import SwiftData
import Testing

private let albumID = ArchiveItemID("6F9619FF-8B86-D011-B42D-00C04FC964FF")

private func makeItem(
    id: String = "0D5C9A1E-3E6B-4C55-9A0B-1B2C3D4E5F60",
    title: String = "Alison",
    kind: ArchiveKind = .track
) -> ArchiveItem {
    ArchiveItem(
        id: ArchiveItemID(id),
        kind: kind,
        title: title,
        artist: "Slowdive",
        genreIDs: ["shoegaze", "dream-pop"],
        tags: ["새벽"],
        rating: 4.5,
        memo: "인트로",
        listenDate: Timestamp(secondsSince1970: 1_775_000_000),
        releaseDate: Timestamp(secondsSince1970: 738_000_000),
        albumID: albumID,
        highlightTrackTitles: ["Souvlaki Space Station"],
        platformIDs: ["spotify": "abc", PlatformIDKey.release(provider: "itunes"): "55"],
        artworkURL: "https://example.com/a.jpg",
        coverImage: [1, 2, 3],
        label: "Creation",
        albumTitle: "Souvlaki",
        distributor: "Sony",
        albumType: "album",
        checkIDs: [.intro, .untilEnd],
        sampleSource: SampleSource(artist: "James Brown", title: "Funky Drummer"),
        discoveryPath: DiscoveryPath(originTitle: "Creep", originArtist: "Radiohead", clue: "프로듀서 Chris Hufford")
    )
}

/// SwiftData 아카이브 저장소(ARC-001~003, ARC-019, #43).
final class ArchiveRepositoryImplTests {
    private let repository: ArchiveRepositoryImpl

    init() throws {
        repository = ArchiveRepositoryImpl(modelContainer: try ArchiveModelContainer.make(inMemory: true))
    }

    @Test func 빈저장소일때_항목을추가하면_모든필드를그대로읽는지() async throws {
        // given
        let item = makeItem()

        // when
        try await repository.add(item)

        // then
        #expect(try await repository.fetchItems() == [item])
    }

    @Test func 같은ID가있을때_추가하면_중복오류를던지는지() async throws {
        // given
        let item = makeItem()
        try await repository.add(item)

        // when / then
        await #expect(throws: ArchiveRepositoryError.duplicateID(item.id)) {
            try await self.repository.add(item)
        }
    }

    @Test func 항목이있을때_수정하면_바뀐값을읽는지() async throws {
        // given
        try await repository.add(makeItem())
        let edited = makeItem(title: "Souvlaki Space Station", kind: .album)

        // when
        try await repository.update(edited)

        // then
        #expect(try await repository.fetchItems() == [edited])
    }

    @Test func 샘플원곡이있는항목일때_샘플원곡을비워수정하면_없는값으로읽는지() async throws {
        // given
        try await repository.add(makeItem())
        let edited = ArchiveItem(
            id: makeItem().id, kind: .track, title: "Alison", artist: "Slowdive", rating: 4,
            listenDate: Timestamp(secondsSince1970: 0)
        )

        // when
        try await repository.update(edited)

        // then
        #expect(try await repository.fetchItems() == [edited])
    }

    @Test func 없는ID일때_수정하면_없음오류를던지는지() async throws {
        // given
        let item = makeItem()

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(item.id)) {
            try await self.repository.update(item)
        }
    }

    @Test func 항목이있을때_삭제하면_목록에서빠지는지() async throws {
        // given
        let item = makeItem()
        try await repository.add(item)

        // when
        try await repository.delete(id: item.id)

        // then
        #expect(try await repository.fetchItems().isEmpty)
    }

    @Test func 없는ID일때_삭제하면_없음오류를던지는지() async throws {
        // given
        let id = ArchiveItemID("9A1B2C3D-0000-4000-8000-000000000000")

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(id)) {
            try await self.repository.delete(id: id)
        }
    }

    @Test func UUID가아닌ID일때_추가하면_잘못된ID오류를던지는지() async throws {
        // given
        let item = makeItem(id: "not-a-uuid")

        // when / then
        await #expect(throws: ArchiveStoreError.invalidID(item.id)) {
            try await self.repository.add(item)
        }
    }
}
