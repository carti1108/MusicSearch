import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct FetchArchiveOverviewUseCaseTests {
    @Test func 청취일이다른항목이있을때_개요를불러오면_청취일최신순으로돌려주는지() async throws {
        // given
        let repository = InMemoryArchiveRepository(items: [
            makeItem(id: "old", listenDate: utc(2025, 1, 1)),
            makeItem(id: "new", listenDate: utc(2026, 3, 1)),
            makeItem(id: "mid", listenDate: utc(2025, 6, 1)),
        ])

        // when
        let overview = try await FetchArchiveOverviewUseCaseImpl(repository: repository).execute()

        // then
        #expect(overview.items.map(\.id.rawValue) == ["new", "mid", "old"])
    }

    @Test func 장르가겹치는항목이있을때_개요를불러오면_총건수와최빈장르와장르목록을세는지() async throws {
        // given
        let repository = InMemoryArchiveRepository(items: [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"]),
            makeItem(id: "2", genreIDs: ["shoegaze"]),
            makeItem(id: "3", genreIDs: ["ambient"]),
        ])

        // when
        let overview = try await FetchArchiveOverviewUseCaseImpl(repository: repository).execute()

        // then
        #expect(overview.totalCount == 3)
        #expect(overview.topGenreID == "shoegaze")
        #expect(overview.genreIDs == ["ambient", "dream-pop", "shoegaze"])
    }

    @Test func 최빈장르가동률일때_개요를만들면_이름순으로앞선장르를고르는지() {
        // given
        let items = [makeItem(id: "1", genreIDs: ["shoegaze"]), makeItem(id: "2", genreIDs: ["ambient"])]

        // when
        let overview = ArchiveOverview(items: items)

        // then
        #expect(overview.topGenreID == "ambient")
    }

    @Test func 항목이없을때_개요를만들면_0건이고최빈장르가없는지() {
        // given / when
        let overview = ArchiveOverview(items: [])

        // then
        #expect(overview.totalCount == 0)
        #expect(overview.topGenreID == nil)
        #expect(overview.genreIDs.isEmpty)
    }

    @Test func 개요가있을때_항목하나를빼면_건수와최빈장르를다시세는지() {
        // given
        let overview = ArchiveOverview(items: [
            makeItem(id: "1", genreIDs: ["shoegaze"]),
            makeItem(id: "2", genreIDs: ["shoegaze"]),
            makeItem(id: "3", genreIDs: ["ambient"]),
        ])

        // when
        let next = overview.removing(id: ArchiveItemID("1")).removing(id: ArchiveItemID("2"))

        // then
        #expect(next.totalCount == 1)
        #expect(next.topGenreID == "ambient")
        #expect(next.genreIDs == ["ambient"])
        #expect(overview.totalCount == 3)
    }
}
