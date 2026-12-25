import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private let now = Timestamp(secondsSince1970: 1_000)
private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0, now: now)
private let creep = CrateTrack(title: "Creep", artist: "Radiohead", albumTitle: "Pablo Honey")
private let producerPath = DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "프로듀서 Chris Hufford")
private let albumPath = DiscoveryPath(originTitle: "Karma Police", originArtist: "Radiohead", clue: "다른 앨범 Pablo Honey")

/// 크레이트에 담기(DIG-004-H, DIG-005-C).
@MainActor
struct AddCrateItemUseCaseTests {
    private func makeUseCase(_ repository: InMemoryCrateRepository) -> AddCrateItemUseCaseImpl {
        AddCrateItemUseCaseImpl(repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar)
    }

    @Test func 크레이트가비었을때_곡을담으면_발견경로와담은시각을함께남기는지() async throws {
        // given
        let repository = InMemoryCrateRepository()

        // when
        let added = try await makeUseCase(repository).execute(creep, discoveryPath: producerPath)

        // then
        #expect(added == CrateItem(id: CrateItemID("id-1"), track: creep, discoveryPath: producerPath, addedAt: now))
        #expect(try await repository.fetchItems() == [added])
    }

    @Test func 같은곡이크레이트에있을때_다른경로로담으면_처음담은항목과경로를그대로두는지() async throws {
        // given
        let existing = makeCrateItem(id: "c1", track: creep, discoveryPath: producerPath)
        let repository = InMemoryCrateRepository(items: [existing])
        let sameSong = CrateTrack(title: "creep", artist: "Radio Head", albumTitle: "Pablo Honey - EP")

        // when
        let added = try await makeUseCase(repository).execute(sameSong, discoveryPath: albumPath)

        // then
        #expect(added == existing)
        #expect(try await repository.fetchItems() == [existing])
    }

    @Test func 제목은같고앨범이다른곡이크레이트에있을때_담으면_따로담는지() async throws {
        // given
        let existing = makeCrateItem(id: "c1", track: creep)
        let repository = InMemoryCrateRepository(items: [existing])
        let liveVersion = CrateTrack(title: "Creep", artist: "Radiohead", albumTitle: "I Might Be Wrong")

        // when
        let added = try await makeUseCase(repository).execute(liveVersion, discoveryPath: albumPath)

        // then
        #expect(try await repository.fetchItems() == [existing, added])
    }
}

/// 크레이트에서 빼기(DIG-004-C).
struct RemoveCrateItemUseCaseTests {
    @Test func 담은곡이둘일때_하나를빼면_나머지만남는지() async throws {
        // given
        let kept = makeCrateItem(id: "c2")
        let repository = InMemoryCrateRepository(items: [makeCrateItem(id: "c1"), kept])

        // when
        try await RemoveCrateItemUseCaseImpl(repository: repository).execute(id: CrateItemID("c1"))

        // then
        #expect(try await repository.fetchItems() == [kept])
    }

    @Test func 없는곡일때_빼면_없음오류를던지는지() async {
        // given
        let useCase = RemoveCrateItemUseCaseImpl(repository: InMemoryCrateRepository())

        // when / then
        await #expect(throws: CrateRepositoryError.itemNotFound(CrateItemID("gone"))) {
            try await useCase.execute(id: CrateItemID("gone"))
        }
    }
}

/// 크레이트 목록(DIG-004-I).
struct FetchCrateUseCaseTests {
    @Test func 곡을여러번담았을때_목록을불러오면_최근에담은순인지() async throws {
        // given
        let old = makeCrateItem(id: "old", addedAt: Timestamp(secondsSince1970: 1))
        let recent = makeCrateItem(id: "recent", addedAt: Timestamp(secondsSince1970: 2))
        let useCase = FetchCrateUseCaseImpl(
            crateRepository: InMemoryCrateRepository(items: [old, recent]), archiveRepository: InMemoryArchiveRepository()
        )

        // when
        let entries = try await useCase.execute()

        // then
        #expect(entries.map(\.item) == [recent, old])
    }

    @Test func 담은곡중하나가아카이브에있을때_목록을불러오면_그곡만기록됨인지() async throws {
        // given
        let recorded = makeCrateItem(id: "c1", track: CrateTrack(title: "Alison", artist: "Slowdive"))
        let notRecorded = makeCrateItem(id: "c2", track: CrateTrack(title: "Machine Gun", artist: "Slowdive"))
        let useCase = FetchCrateUseCaseImpl(
            crateRepository: InMemoryCrateRepository(items: [recorded, notRecorded]),
            archiveRepository: InMemoryArchiveRepository(items: [makeItem(id: "a1", title: "alison", artist: "Slowdive")])
        )

        // when
        let entries = try await useCase.execute()

        // then
        #expect(entries.filter(\.isRecorded).map(\.item) == [recorded])
        #expect(entries.filter { !$0.isRecorded }.map(\.item) == [notRecorded])
    }
}

/// 크레이트에서 정식으로 기록하기(DIG-004-C·F, DIG-005-C).
@MainActor
struct RecordCrateItemUseCaseTests {
    private let crateItem = makeCrateItem(id: "c1", track: creep, discoveryPath: producerPath)

    private func makeUseCase(
        crate: any CrateRepository, archive: InMemoryArchiveRepository
    ) -> RecordCrateItemUseCaseImpl {
        RecordCrateItemUseCaseImpl(
            saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                repository: archive, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
            ),
            crateRepository: crate
        )
    }

    private func makeDraft() -> ArchiveItemDraft {
        var draft = ArchiveItemDraft.new(listenDate: now)
        draft.fill(from: crateItem)
        draft.genreIDs = ["alternative-rock"]
        return draft
    }

    @Test func 크레이트에담은곡일때_기록하면_발견경로를옮겨저장하고크레이트에서빼는지() async throws {
        // given
        let crate = InMemoryCrateRepository(items: [crateItem])
        let archive = InMemoryArchiveRepository()

        // when
        let saved = try await makeUseCase(crate: crate, archive: archive).execute(makeDraft(), crateItemID: crateItem.id)

        // then
        #expect(saved.discoveryPath == producerPath)
        #expect(try await archive.fetchItems() == [saved])
        #expect(try await crate.fetchItems().isEmpty)
    }

    @Test func 같은기록이이미있을때_기록하면_중복오류를내고크레이트에그대로두는지() async throws {
        // given
        let existing = ArchiveItem(
            id: ArchiveItemID("a1"), kind: .track, title: "Creep", artist: "Radiohead", rating: 3,
            listenDate: now, albumTitle: "Pablo Honey"
        )
        let crate = InMemoryCrateRepository(items: [crateItem])
        let useCase = makeUseCase(crate: crate, archive: InMemoryArchiveRepository(items: [existing]))

        // when / then
        await #expect(throws: ArchiveSaveError.duplicate(existing)) {
            try await useCase.execute(makeDraft(), crateItemID: crateItem.id)
        }
        #expect(try await crate.fetchItems() == [crateItem])
    }

    @Test func 크레이트에서빼지못할때_기록하면_저장한기록을그대로돌려주는지() async throws {
        // given
        let archive = InMemoryArchiveRepository()
        let useCase = makeUseCase(crate: InMemoryCrateRepository(), archive: archive)

        // when
        let saved = try await useCase.execute(makeDraft(), crateItemID: crateItem.id)

        // then
        #expect(try await archive.fetchItems() == [saved])
    }
}
