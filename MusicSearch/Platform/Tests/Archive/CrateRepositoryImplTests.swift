import Foundation
import IOSPlatform
import SharedArchiveDomain
import SharedCommonDomain
import SwiftData
import Testing

private func makeItem(id: String = "0D5C9A1E-3E6B-4C55-9A0B-1B2C3D4E5F60", title: String = "Creep") -> CrateItem {
    CrateItem(
        id: CrateItemID(id),
        track: CrateTrack(
            title: title,
            artist: "Radiohead",
            albumTitle: "Pablo Honey",
            artworkURL: "https://example.com/a.jpg",
            releaseDate: CivilDate(year: 1993, month: 2, day: 22),
            platformIDs: ["itunes": "1"]
        ),
        discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "프로듀서 Chris Hufford"),
        addedAt: Timestamp(secondsSince1970: 1_775_000_000)
    )
}

/// SwiftData 크레이트 저장소(DIG-004, #118).
final class CrateRepositoryImplTests {
    private let container: ModelContainer
    private let repository: CrateRepositoryImpl

    init() throws {
        container = try ArchiveModelContainer.make(inMemory: true)
        repository = CrateRepositoryImpl(modelContainer: container)
    }

    @Test func 빈크레이트일때_곡을담으면_모든필드를그대로읽는지() async throws {
        // given
        let item = makeItem()

        // when
        try await repository.add(item)

        // then
        #expect(try await repository.fetchItems() == [item])
    }

    @Test func 앨범과커버와발매일이없는곡일때_담으면_없는값그대로읽는지() async throws {
        // given
        let item = CrateItem(
            id: makeItem().id,
            track: CrateTrack(title: "Creep", artist: "Radiohead"),
            discoveryPath: makeItem().discoveryPath,
            addedAt: Timestamp(secondsSince1970: 0)
        )

        // when
        try await repository.add(item)

        // then
        #expect(try await repository.fetchItems() == [item])
    }

    @Test func 크레이트에곡이있을때_아카이브를불러오면_기록에섞이지않는지() async throws {
        // given
        try await repository.add(makeItem())

        // when
        let records = try await ArchiveRepositoryImpl(modelContainer: container).fetchItems()

        // then
        #expect(records.isEmpty)
    }

    @Test func 같은ID가있을때_담으면_중복오류를던지는지() async throws {
        // given
        let item = makeItem()
        try await repository.add(item)

        // when / then
        await #expect(throws: CrateRepositoryError.duplicateID(item.id)) {
            try await self.repository.add(item)
        }
    }

    @Test func 담은곡이둘일때_하나를빼면_나머지만남는지() async throws {
        // given
        let kept = makeItem(id: "9A1B2C3D-0000-4000-8000-000000000000", title: "High and Dry")
        try await repository.add(makeItem())
        try await repository.add(kept)

        // when
        try await repository.remove(id: makeItem().id)

        // then
        #expect(try await repository.fetchItems() == [kept])
    }

    @Test func 없는ID일때_빼면_없음오류를던지는지() async throws {
        // given
        let id = makeItem().id

        // when / then
        await #expect(throws: CrateRepositoryError.itemNotFound(id)) {
            try await self.repository.remove(id: id)
        }
    }

    @Test func UUID가아닌ID일때_담으면_잘못된ID오류를던지는지() async throws {
        // given
        let item = makeItem(id: "not-a-uuid")

        // when / then
        await #expect(throws: CrateStoreError.invalidID(item.id)) {
            try await self.repository.add(item)
        }
    }
}
