import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct FetchArchiveTagsUseCaseTests {
    @Test func 태그가달린기록이있을때_불러오면_많이쓴순으로돌려주는지() async throws {
        // given
        let repository = InMemoryArchiveRepository(items: [
            makeItem(id: "1", tags: ["#드라이브"]),
            makeItem(id: "2", tags: ["#새벽", "#드라이브"]),
        ])

        // when
        let tags = try await FetchArchiveTagsUseCaseImpl(repository: repository).execute()

        // then
        #expect(tags.map(\.name) == ["#드라이브", "#새벽"])
    }
}
