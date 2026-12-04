import SharedArchiveDomain
import SharedArchiveTesting
import Testing

@Suite("InMemoryArchiveRepository")
struct InMemoryArchiveRepositoryTests {
    @Test("앨범과 하이라이트 곡을 저장하고 다시 조회한다")
    func saveAndFetchAlbumWithTracks() async throws {
        // Given
        let repository = InMemoryArchiveRepository()
        let album = makeItem(id: "album", kind: .album, highlightTrackTitles: ["Track 2"])
        let track = makeItem(id: "track", albumID: album.id)

        // When
        try await repository.add(album)
        try await repository.add(track)
        let items = try await repository.fetchItems()

        // Then
        #expect(items == [album, track])
        #expect(items.tracks(linkedTo: album) == [track])
    }

    @Test("수정과 삭제")
    func updateAndDelete() async throws {
        // Given
        let original = makeItem(id: "1")
        let repository = InMemoryArchiveRepository(items: [original, makeItem(id: "2")])
        let updated = makeItem(id: "1", isAnchor: true)

        // When
        try await repository.update(updated)
        try await repository.delete(id: ArchiveItemID("2"))

        // Then
        #expect(try await repository.fetchItems() == [updated])
    }

    @Test("없는 항목을 수정하거나 삭제하면 itemNotFound, 같은 ID를 추가하면 duplicateID")
    func errors() async throws {
        let repository = InMemoryArchiveRepository(items: [makeItem(id: "1")])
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
