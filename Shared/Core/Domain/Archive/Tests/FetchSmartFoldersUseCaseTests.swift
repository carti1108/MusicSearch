import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct FetchSmartFoldersUseCaseTests {
    /// 한국 시간(UTC+9)
    private func useCase(_ items: [ArchiveItem]) -> FetchSmartFoldersUseCaseImpl {
        FetchSmartFoldersUseCaseImpl(
            repository: InMemoryArchiveRepository(items: items),
            calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600)
        )
    }

    @Test func 연도가다른항목과발매일없는항목이있을때_스마트폴더를불러오면_연도폴더가최신순이고발매일없는항목은빠지는지() async throws {
        // given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 3, 1), releaseDate: utc(2024, 5, 1)),
            makeItem(id: "2", listenDate: utc(2025, 3, 1), releaseDate: utc(2026, 1, 1)),
            makeItem(id: "3", listenDate: utc(2026, 4, 1)),
        ]

        // when
        let smart = try await useCase(items).execute()

        // then
        #expect(smart.releaseYear.map(\.title) == ["2026년 발매", "2024년 발매"])
        #expect(smart.releaseYear.map(\.subtitle) == ["1 곡", "1 곡"])
        #expect(smart.listenYear.map(\.title) == ["2026년 청취", "2025년 청취"])
        #expect(smart.listenYear.map(\.subtitle) == ["2 곡", "1 곡"])
    }

    @Test func 태그가다른항목이있을때_스마트폴더를불러오면_태그는많이쓴순이고같으면이름순인지() async throws {
        // given
        let items = [
            makeItem(id: "1", tags: ["#새벽", "#드라이브"]),
            makeItem(id: "2", tags: ["#새벽"]),
            makeItem(id: "3", tags: ["#가을"]),
        ]

        // when
        let smart = try await useCase(items).execute()

        // then
        #expect(smart.tag.map(\.title) == ["#새벽", "#가을", "#드라이브"])
        #expect(smart.tag.map(\.subtitle) == ["2 곡", "1 곡", "1 곡"])
        #expect(smart.tag.first?.type == .tag("#새벽"))
    }

    @Test func 장르와별점이다른항목이있을때_스마트폴더를불러오면_장르는이름순별점은높은순인지() async throws {
        // given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 2),
        ]

        // when
        let smart = try await useCase(items).execute()

        // then
        #expect(smart.genre.map(\.title) == ["dream-pop", "shoegaze"])
        #expect(smart.genre.map(\.subtitle) == ["2 곡", "1 곡"])
        #expect(smart.rating.map(\.title) == ["★★★★☆", "★★☆☆☆"])
    }
}
