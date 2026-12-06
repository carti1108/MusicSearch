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
