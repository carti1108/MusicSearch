import SharedArchiveDomain
import SharedArchiveTesting
import Testing

@Suite("FetchFolderContentsUseCase")
struct FetchFolderContentsUseCaseTests {
    /// 한국 시간(UTC+9)
    private func useCase(_ items: [ArchiveItem]) -> FetchFolderContentsUseCaseImpl {
        FetchFolderContentsUseCaseImpl(
            repository: InMemoryArchiveRepository(items: items),
            calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600)
        )
    }

    @Test("월 경계: UTC 3월 31일 20시는 한국 시간 4월이다")
    func monthBoundaryUsesCalendarOffset() async throws {
        // Given
        let items = [makeItem(id: "1", listenDate: utc(2026, 3, 31, hour: 20))]

        // When
        let contents = try await useCase(items).execute(folder: .listenYear(2026))

        // Then
        #expect(contents.folders?.map(\.title) == ["04월"])
        #expect(contents.folders?.map(\.type) == [.listenMonth(year: 2026, month: 4)])
    }

    @Test("월 폴더 안은 주차로 나뉜다")
    func weekFolders() async throws {
        // Given (한국 시간 2026-08-01 토 = 1주차, 08-02 일 = 2주차)
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 1, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "3", listenDate: utc(2026, 8, 3, hour: 1)),
        ]

        // When
        let contents = try await useCase(items).execute(folder: .listenMonth(year: 2026, month: 8))

        // Then
        #expect(contents.folders?.map(\.title) == ["1주차", "2주차"])
        #expect(contents.folders?.map(\.subtitle) == ["1 곡", "2 곡"])
    }

    @Test("주차 폴더는 그 주의 항목을 돌려준다")
    func weekContents() async throws {
        // Given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 1, hour: 1)),
        ]

        // When
        let contents = try await useCase(items).execute(folder: .listenWeek(year: 2026, month: 8, week: 2))

        // Then
        #expect(contents.items?.map(\.id.rawValue) == ["1"])
    }

    @Test("발매일이 없는 항목은 발매 월 폴더에서 빠진다")
    func releaseMonthSkipsMissingDates() async throws {
        let items = [
            makeItem(id: "1", releaseDate: utc(2024, 5, 10)),
            makeItem(id: "2"),
        ]
        let contents = try await useCase(items).execute(folder: .releaseYear(2024))
        #expect(contents.folders?.map(\.title) == ["05월"])
    }

    @Test("장르·별점 폴더는 바로 항목 목록이다")
    func genreAndRatingContents() async throws {
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 4),
        ]
        #expect(try await useCase(items).execute(folder: .genre(id: "shoegaze")).items?.map(\.id.rawValue) == ["1"])
        #expect(try await useCase(items).execute(folder: .rating(4)).items?.map(\.id.rawValue) == ["1", "2"])
    }
}
