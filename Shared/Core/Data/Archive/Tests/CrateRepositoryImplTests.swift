import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private let item = CrateItem(
    id: CrateItemID("1"),
    track: CrateTrack(
        title: "Creep",
        artist: "Radiohead",
        albumTitle: "Pablo Honey",
        artworkURL: "https://example.com/a.jpg",
        releaseDate: CivilDate(year: 1993, month: 2, day: 22),
        platformIDs: ["itunes": "1"]
    ),
    discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "프로듀서 Chris Hufford"),
    addedAt: Timestamp(secondsSince1970: 1_775_000_000)
)

/// `item`이 저장된 모양. 발매일은 1970-01-01부터의 일수다.
private let record = CrateItemRecordDTO(
    id: "1",
    title: "Creep",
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

private func makeRecord(id: String) -> CrateItemRecordDTO {
    CrateItemRecordDTO(
        id: id, title: "title-\(id)", artist: "artist",
        discoveryOriginTitle: "", discoveryOriginArtist: "", discoveryClue: "", addedAtSince1970: 0
    )
}

/// 로컬 저장소의 기록과 크레이트 항목 사이의 변환(DIG-004, DIG-005).
struct CrateRepositoryImplTests {
    @Test func 빈크레이트일때_모든값이있는곡을담으면_저장기록으로바꿔넘기는지() async throws {
        // given
        let local = InMemoryCrateLocalDataSource()

        // when
        try await CrateRepositoryImpl(local: local).add(item)

        // then
        #expect(await local.records == [record])
    }

    @Test func 모든값이있는기록일때_불러오면_크레이트항목으로바꾸는지() async throws {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(records: [record]))

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items == [item])
    }

    @Test func 앨범과커버와발매일이없는기록일때_불러오면_없는값그대로읽는지() async throws {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(records: [makeRecord(id: "1")]))

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items.map(\.track) == [CrateTrack(title: "title-1", artist: "artist")])
    }

    @Test func 담은곡이둘일때_하나를빼면_그기록만지우는지() async throws {
        // given
        let local = InMemoryCrateLocalDataSource(records: [makeRecord(id: "1"), makeRecord(id: "2")])

        // when
        try await CrateRepositoryImpl(local: local).remove(id: CrateItemID("1"))

        // then
        #expect(await local.records == [makeRecord(id: "2")])
    }
}

/// 로컬 저장소 오류 → 도메인 오류.
struct CrateRepositoryImplErrorTests {
    @Test func 같은ID가있을때_담으면_중복오류를던지는지() async {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(records: [record]))

        // when / then
        await #expect(throws: CrateRepositoryError.duplicateID(item.id)) { try await repository.add(item) }
    }

    @Test func 없는ID일때_빼면_없음오류를던지는지() async {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource())

        // when / then
        await #expect(throws: CrateRepositoryError.itemNotFound(item.id)) { try await repository.remove(id: item.id) }
    }

    @Test func 저장소가받지않는ID일때_담으면_잘못된ID오류를던지는지() async {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(failure: .invalidID("1")))

        // when / then
        await #expect(throws: CrateRepositoryError.invalidID(item.id)) { try await repository.add(item) }
    }

    @Test func 저장소를읽지못할때_불러오면_저장소오류를던지는지() async {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(failure: .storageFailed))

        // when / then
        await #expect(throws: CrateRepositoryError.storageFailed) { try await repository.fetchItems() }
    }

    @Test func 저장소에쓰지못할때_빼면_저장소오류를던지는지() async {
        // given
        let repository = CrateRepositoryImpl(local: InMemoryCrateLocalDataSource(failure: .storageFailed))

        // when / then
        await #expect(throws: CrateRepositoryError.storageFailed) { try await repository.remove(id: item.id) }
    }
}
