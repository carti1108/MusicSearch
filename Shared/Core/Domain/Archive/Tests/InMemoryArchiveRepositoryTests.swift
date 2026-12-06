import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct InMemoryArchiveRepositoryTests {
    @Test func 빈저장소일때_앨범과연결된곡을추가하면_다시조회되는지() async throws {
        // given
        let repository = InMemoryArchiveRepository()
        let album = makeItem(id: "album", kind: .album, highlightTrackTitles: ["Track 2"])
        let track = makeItem(id: "track", albumID: album.id)

        // when
        try await repository.add(album)
        try await repository.add(track)
        let items = try await repository.fetchItems()

        // then
        #expect(items == [album, track])
        #expect(items.tracks(linkedTo: album) == [track])
    }

    @Test func 항목이둘있을때_하나를수정하고하나를삭제하면_수정한항목만남는지() async throws {
        // given
        let original = makeItem(id: "1")
        let repository = InMemoryArchiveRepository(items: [original, makeItem(id: "2")])
        let updated = makeItem(id: "1", isAnchor: true)

        // when
        try await repository.update(updated)
        try await repository.delete(id: ArchiveItemID("2"))

        // then
        #expect(try await repository.fetchItems() == [updated])
    }

    @Test func 항목이하나있을때_없는항목을고치거나지우거나같은ID를추가하면_오류를던지는지() async throws {
        // given
        let repository = InMemoryArchiveRepository(items: [makeItem(id: "1")])

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(ArchiveItemID("x"))) {
            try await repository.update(makeItem(id: "x"))
        }
        await #expect(throws: ArchiveRepositoryError.itemNotFound(ArchiveItemID("x"))) {
            try await repository.delete(id: ArchiveItemID("x"))
        }
        await #expect(throws: ArchiveRepositoryError.duplicateID(ArchiveItemID("1"))) {
            try await repository.add(makeItem(id: "1"))
        }
    }
}
