import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct DeleteArchiveItemUseCaseTests {
    @Test func 항목이있을때_삭제하면_저장소에서빠지는지() async throws {
        // given
        let repository = InMemoryArchiveRepository(items: [makeItem(id: "1"), makeItem(id: "2")])

        // when
        try await DeleteArchiveItemUseCaseImpl(repository: repository).execute(id: ArchiveItemID("1"))

        // then
        #expect(try await repository.fetchItems().map(\.id.rawValue) == ["2"])
    }

    @Test func 없는항목을삭제하면_저장소오류를그대로던지는지() async {
        // given
        let repository = InMemoryArchiveRepository()

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(ArchiveItemID("x"))) {
            try await DeleteArchiveItemUseCaseImpl(repository: repository).execute(id: ArchiveItemID("x"))
        }
    }
}
