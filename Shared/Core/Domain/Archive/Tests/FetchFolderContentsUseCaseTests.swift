import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct FetchFolderContentsUseCaseTests {
    /// 한국 시간(UTC+9)
    private func useCase(_ items: [ArchiveItem]) -> FetchFolderContentsUseCaseImpl {
        FetchFolderContentsUseCaseImpl(
            repository: InMemoryArchiveRepository(items: items),
            calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600)
        )
    }

    @Test func UTC3월31일20시에들은항목이있을때_청취연도폴더를열면_한국시간4월폴더에들어가는지() async throws {
        // given
        let items = [makeItem(id: "1", listenDate: utc(2026, 3, 31, hour: 20))]

        // when
        let contents = try await useCase(items).execute(folder: .listenYear(2026))

        // then
        #expect(contents.folders?.map(\.title) == ["04월"])
        #expect(contents.folders?.map(\.type) == [.listenMonth(year: 2026, month: 4)])
    }

    @Test func 한달에여러주의항목이있을때_월폴더를열면_주차폴더로나뉘는지() async throws {
        // given (한국 시간 2026-08-01 토 = 1주차, 08-02 일 = 2주차)
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 1, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "3", listenDate: utc(2026, 8, 3, hour: 1)),
        ]

        // when
        let contents = try await useCase(items).execute(folder: .listenMonth(year: 2026, month: 8))

        // then
        #expect(contents.folders?.map(\.title) == ["1주차", "2주차"])
        #expect(contents.folders?.map(\.subtitle) == ["1 곡", "2 곡"])
    }

    @Test func 여러주의항목이있을때_주차폴더를열면_그주의항목만돌려주는지() async throws {
        // given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 1, hour: 1)),
        ]

        // when
        let contents = try await useCase(items).execute(folder: .listenWeek(year: 2026, month: 8, week: 2))

        // then
        #expect(contents.items?.map(\.id.rawValue) == ["1"])
    }

    @Test func 발매일이없는항목이있을때_발매연도폴더를열면_월폴더에서빠지는지() async throws {
        // given
        let items = [
            makeItem(id: "1", releaseDate: utc(2024, 5, 10)),
            makeItem(id: "2"),
        ]

        // when
        let contents = try await useCase(items).execute(folder: .releaseYear(2024))

        // then
        #expect(contents.folders?.map(\.title) == ["05월"])
    }

    @Test func 태그가다른항목이있을때_태그폴더를열면_대소문자없이그태그항목만돌려주는지() async throws {
        // given
        let items = [
            makeItem(id: "1", tags: ["#Drive"]),
            makeItem(id: "2", tags: ["#새벽"]),
        ]

        // when / then
        #expect(try await useCase(items).execute(folder: .tag("#drive")).items?.map(\.id.rawValue) == ["1"])
    }

    @Test func 장르와별점이다른항목이있을때_장르나별점폴더를열면_바로항목목록을돌려주는지() async throws {
        // given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 4),
        ]

        // when / then
        #expect(try await useCase(items).execute(folder: .genre(id: "shoegaze")).items?.map(\.id.rawValue) == ["1"])
        #expect(try await useCase(items).execute(folder: .rating(4)).items?.map(\.id.rawValue) == ["1", "2"])
    }

    @Test func 아티스트기록이여럿있을때_아티스트폴더를열면_참여한기록만최신순으로돌려주는지() async throws {
        // given
        let items = [
            makeItem(id: "1", artist: "the beatles", listenDate: utc(2026, 1, 1)),
            makeItem(id: "2", artist: "Billy Preston feat. The Beatles", listenDate: utc(2026, 3, 1)),
            makeItem(id: "3", artist: "Oasis", listenDate: utc(2026, 2, 1)),
        ]

        // when
        let contents = try await useCase(items).execute(folder: .artist(key: ArtistName.key("The Beatles")))

        // then
        #expect(contents.items?.map(\.id.rawValue) == ["2", "1"])
    }
}
