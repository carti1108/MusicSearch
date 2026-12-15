import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct FetchArtistStatsUseCaseTests {
    private func stats(_ items: [ArchiveItem]) async throws -> ArtistStats {
        try await FetchArtistStatsUseCaseImpl(repository: InMemoryArchiveRepository(items: items)).execute()
    }

    @Test func 피처링곡이있을때_집계하면_참여아티스트마다한건씩세는지() async throws {
        // given
        let items = [
            makeItem(id: "1", artist: "A feat. B"),
            makeItem(id: "2", artist: "A"),
        ]

        // when
        let result = try await stats(items)

        // then
        #expect(result.artists.map(\.displayName) == ["A", "B"])
        #expect(result.artists.map(\.count) == [2, 1])
    }

    @Test func 곡과앨범기록이섞였을때_집계하면_둘다세는지() async throws {
        // given
        let items = [
            makeItem(id: "1", kind: .track, artist: "A"),
            makeItem(id: "2", kind: .album, artist: "A"),
        ]

        // when
        let result = try await stats(items)

        // then
        #expect(result.artists.first?.count == 2)
    }

    @Test func 한기록에같은아티스트가두번나올때_집계하면_한건만세는지() async throws {
        // given
        let items = [makeItem(id: "1", artist: "A, a")]

        // when
        let result = try await stats(items)

        // then
        #expect(result.artists.map(\.count) == [1])
    }

    @Test func 표기가다른같은아티스트일때_집계하면_가장최근기록표기로보이는지() async throws {
        // given
        let items = [
            makeItem(id: "1", artist: "the beatles", listenDate: utc(2026, 1, 1)),
            makeItem(id: "2", artist: "The Beatles", listenDate: utc(2026, 3, 1)),
        ]

        // when
        let result = try await stats(items)

        // then
        #expect(result.artists.map(\.displayName) == ["The Beatles"])
        #expect(result.artists.first?.latestItem.id == ArchiveItemID("2"))
    }

    @Test func 기록수가같은아티스트가있을때_집계하면_최근에들은순그다음이름순인지() async throws {
        // given
        let items = [
            makeItem(id: "1", artist: "C", listenDate: utc(2026, 1, 1)),
            makeItem(id: "2", artist: "B", listenDate: utc(2026, 2, 1)),
            makeItem(id: "3", artist: "A", listenDate: utc(2026, 1, 1)),
            makeItem(id: "4", artist: "D", listenDate: utc(2026, 1, 1)),
            makeItem(id: "5", artist: "D", listenDate: utc(2025, 1, 1)),
        ]

        // when
        let result = try await stats(items)

        // then
        #expect(result.artists.map(\.displayName) == ["D", "B", "A", "C"])
    }

    @Test func 기록이있을때_집계하면_요약에총기록과아티스트수와최빈장르가담기는지() async throws {
        // given
        let items = [
            makeItem(id: "1", artist: "A feat. B", genreIDs: ["shoegaze"]),
            makeItem(id: "2", artist: "C", genreIDs: ["shoegaze", "dream-pop"]),
        ]

        // when
        let result = try await stats(items)

        // then
        #expect(result.totalCount == 2)
        #expect(result.artistCount == 3)
        #expect(result.topGenreID == "shoegaze")
    }

    @Test func 기록이없을때_집계하면_비어있는지() async throws {
        // when
        let result = try await stats([])

        // then
        #expect(result.totalCount == 0)
        #expect(result.artists.isEmpty)
        #expect(result.topGenreID == nil)
    }
}
