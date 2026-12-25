import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private let item = ArchiveItem(
    id: ArchiveItemID("1"),
    kind: .album,
    title: "Souvlaki",
    artist: "Slowdive",
    genreIDs: ["shoegaze", "dream-pop"],
    tags: ["새벽"],
    rating: 4.5,
    memo: "인트로",
    listenDate: Timestamp(secondsSince1970: 1_775_000_000),
    releaseDate: Timestamp(secondsSince1970: 738_000_000),
    albumID: ArchiveItemID("2"),
    highlightTrackTitles: ["Souvlaki Space Station"],
    platformIDs: ["spotify": "abc"],
    artworkURL: "https://example.com/a.jpg",
    coverImage: [1, 2, 3],
    label: "Creation",
    albumTitle: "Souvlaki",
    distributor: "Sony",
    albumType: "album",
    checkIDs: [.untilEnd, .intro],
    sampleSource: SampleSource(artist: "James Brown", title: "Funky Drummer"),
    discoveryPath: DiscoveryPath(originTitle: "Creep", originArtist: "Radiohead", clue: "프로듀서 Chris Hufford")
)

/// `item`이 저장된 모양.
private let record = ArchiveItemRecordDTO(
    id: "1",
    kind: "album",
    title: "Souvlaki",
    artist: "Slowdive",
    genreIDs: ["shoegaze", "dream-pop"],
    tags: ["새벽"],
    rating: 4.5,
    memo: "인트로",
    listenDateSince1970: 1_775_000_000,
    releaseDateSince1970: 738_000_000,
    albumID: "2",
    highlightTrackTitles: ["Souvlaki Space Station"],
    platformIDs: ["spotify": "abc"],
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

private func makeRecord(
    id: String = "1",
    kind: String = "track",
    sampleArtist: String? = nil,
    sampleTitle: String? = nil,
    discoveryOriginTitle: String? = nil,
    discoveryOriginArtist: String? = nil,
    discoveryClue: String? = nil
) -> ArchiveItemRecordDTO {
    ArchiveItemRecordDTO(
        id: id, kind: kind, title: "title-\(id)", artist: "artist", rating: 3, listenDateSince1970: 0,
        sampleArtist: sampleArtist, sampleTitle: sampleTitle,
        discoveryOriginTitle: discoveryOriginTitle, discoveryOriginArtist: discoveryOriginArtist, discoveryClue: discoveryClue
    )
}

/// 로컬 저장소의 기록과 도메인 항목 사이의 변환(ARC-019, ARC-022, DIG-005, DIG-007).
struct ArchiveRepositoryImplTests {
    @Test func 빈저장소일때_모든값이있는항목을추가하면_저장기록으로바꿔넘기는지() async throws {
        // given
        let local = InMemoryArchiveLocalDataSource()

        // when
        try await ArchiveRepositoryImpl(local: local).add(item)

        // then
        #expect(await local.records == [record])
    }

    @Test func 모든값이있는기록일때_불러오면_도메인항목으로바꾸는지() async throws {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(records: [record]))

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items == [item])
    }

    @Test func 기록이여럿일때_불러오면_저장소가준순서를지키는지() async throws {
        // given
        let repository = ArchiveRepositoryImpl(
            local: InMemoryArchiveLocalDataSource(records: [makeRecord(id: "2"), makeRecord(id: "1")])
        )

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items.map(\.id.rawValue) == ["2", "1"])
    }

    @Test func 모르는종류의기록일때_불러오면_곡으로읽는지() async throws {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(records: [makeRecord(kind: "mixtape")]))

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items.map(\.kind) == [.track])
    }

    @Test func 샘플원곡이한칸만있는기록일때_불러오면_다른칸을빈글자로읽는지() async throws {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(records: [makeRecord(sampleTitle: "Funky Drummer")]))

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items.map(\.sampleSource) == [SampleSource(artist: "", title: "Funky Drummer")])
    }

    @Test func 발견경로가일부만있는기록일때_불러오면_발견경로가없는지() async throws {
        // given
        let repository = ArchiveRepositoryImpl(
            local: InMemoryArchiveLocalDataSource(records: [makeRecord(discoveryOriginTitle: "Creep", discoveryClue: "프로듀서")])
        )

        // when
        let items = try await repository.fetchItems()

        // then
        #expect(items.map(\.discoveryPath) == [nil])
    }

    @Test func 저장한항목이있을때_수정하면_바뀐기록을넘기는지() async throws {
        // given
        let local = InMemoryArchiveLocalDataSource(records: [makeRecord(id: "1"), makeRecord(id: "2")])

        // when
        try await ArchiveRepositoryImpl(local: local).update(item)

        // then
        #expect(await local.records == [record, makeRecord(id: "2")])
    }

    @Test func 저장한항목이있을때_삭제하면_그기록만지우는지() async throws {
        // given
        let local = InMemoryArchiveLocalDataSource(records: [makeRecord(id: "1"), makeRecord(id: "2")])

        // when
        try await ArchiveRepositoryImpl(local: local).delete(id: ArchiveItemID("1"))

        // then
        #expect(await local.records == [makeRecord(id: "2")])
    }
}

/// 로컬 저장소 오류 → 도메인 오류(ARC-003).
struct ArchiveRepositoryImplErrorTests {
    @Test func 같은ID가있을때_추가하면_중복오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(records: [record]))

        // when / then
        await #expect(throws: ArchiveRepositoryError.duplicateID(item.id)) { try await repository.add(item) }
    }

    @Test func 없는ID일때_수정하면_없음오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource())

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(item.id)) { try await repository.update(item) }
    }

    @Test func 없는ID일때_삭제하면_없음오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource())

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(item.id)) { try await repository.delete(id: item.id) }
    }

    @Test func 저장소가받지않는ID일때_추가하면_잘못된ID오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(failure: .invalidID("1")))

        // when / then
        await #expect(throws: ArchiveRepositoryError.invalidID(item.id)) { try await repository.add(item) }
    }

    @Test func 저장소를읽지못할때_불러오면_저장소오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(failure: .storageFailed))

        // when / then
        await #expect(throws: ArchiveRepositoryError.storageFailed) { try await repository.fetchItems() }
    }

    @Test func 저장소에쓰지못할때_추가하면_저장소오류를던지는지() async {
        // given
        let repository = ArchiveRepositoryImpl(local: InMemoryArchiveLocalDataSource(failure: .storageFailed))

        // when / then
        await #expect(throws: ArchiveRepositoryError.storageFailed) { try await repository.add(item) }
    }
}
