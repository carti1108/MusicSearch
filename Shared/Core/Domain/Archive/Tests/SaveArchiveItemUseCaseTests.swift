import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0)

@MainActor
struct SaveArchiveItemUseCaseTests {
    @Test func 새기록일때_저장하면_새ID로추가하는지() async throws {
        // given
        let repository = InMemoryArchiveRepository()
        let useCase = SaveArchiveItemUseCaseImpl(
            repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.title = "Alison"
        draft.artist = "Slowdive"
        draft.genreIDs = ["shoegaze"]

        // when
        let saved = try await useCase.execute(draft)

        // then
        #expect(saved.id == ArchiveItemID("id-1"))
        #expect(try await repository.fetchItems() == [saved])
    }

    @Test func 같은기록이있을때_새로저장하면_기존기록과함께중복오류를내는지() async throws {
        // given
        let existing = makeItem(id: "a1", title: "Alison", artist: "Slowdive")
        let repository = InMemoryArchiveRepository(items: [existing])
        let useCase = SaveArchiveItemUseCaseImpl(
            repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.title = "alison"
        draft.artist = "Slowdive"
        draft.genreIDs = ["shoegaze"]

        // when / then
        await #expect(throws: ArchiveSaveError.duplicate(existing)) { try await useCase.execute(draft) }
        #expect(try await repository.fetchItems() == [existing])
    }

    @Test func 수정해서다른기록과같아졌을때_저장하면_중복오류를내는지() async throws {
        // given
        let other = makeItem(id: "a1", title: "Alison", artist: "Slowdive")
        let editing = makeItem(id: "a2", title: "Machine Gun", artist: "Slowdive")
        let repository = InMemoryArchiveRepository(items: [other, editing])
        let useCase = SaveArchiveItemUseCaseImpl(
            repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )
        var draft = ArchiveItemDraft(editing: editing, calendar: calendar)
        draft.title = "Alison"

        // when / then
        await #expect(throws: ArchiveSaveError.duplicate(other)) { try await useCase.execute(draft) }
    }

    @Test func 수정중인기록일때_저장하면_같은ID로덮어쓰는지() async throws {
        // given
        let original = ArchiveItem(
            id: ArchiveItemID("a1"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
            rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )
        let repository = InMemoryArchiveRepository(items: [original])
        let useCase = SaveArchiveItemUseCaseImpl(
            repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )
        var draft = ArchiveItemDraft(editing: original, calendar: calendar)
        draft.setRating(5)

        // when
        let saved = try await useCase.execute(draft)

        // then
        #expect(saved.id == ArchiveItemID("a1"))
        #expect(try await repository.fetchItems().map(\.rating) == [5])
    }

    @Test func 수정중인기록이저장소에없을때_저장하면_오류를던지는지() async {
        // given
        let missing = ArchiveItem(
            id: ArchiveItemID("gone"), kind: .track, title: "A", artist: "B", rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )
        let useCase = SaveArchiveItemUseCaseImpl(
            repository: InMemoryArchiveRepository(), idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )

        // when / then
        await #expect(throws: ArchiveRepositoryError.self) {
            try await useCase.execute(ArchiveItemDraft(editing: missing, calendar: calendar))
        }
    }
}

@MainActor
struct SuggestGenresUseCaseTests {
    @Test func 서버가제안을돌려줄때_제안을요청하면_그대로돌려주는지() async throws {
        // given
        let suggestion = GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock")
        let useCase = SuggestGenresUseCaseImpl(repository: FakeGenreSuggestionRepository(suggest: .success([suggestion])))

        // when
        let result = try await useCase.execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(result == [suggestion])
    }
}
