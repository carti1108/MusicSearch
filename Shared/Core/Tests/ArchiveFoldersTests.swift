import SharedCore
import SharedCoreTesting
import Testing

@Suite("ArchiveFolders")
struct ArchiveFoldersTests {
    /// 한국 시간(UTC+9)
    let folders = ArchiveFolders(calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600))

    @Test("발매·청취 연도 폴더는 최신 연도부터, 발매일이 없는 항목은 발매 폴더에서 빠진다")
    func yearFolders() {
        // Given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 3, 1), releaseDate: utc(2024, 5, 1)),
            makeItem(id: "2", listenDate: utc(2025, 3, 1), releaseDate: utc(2026, 1, 1)),
            makeItem(id: "3", listenDate: utc(2026, 4, 1)),
        ]

        // When
        let smart = folders.smartFolders(for: items)

        // Then
        #expect(smart.releaseYear.map(\.title) == ["2026년 발매", "2024년 발매"])
        #expect(smart.releaseYear.map(\.subtitle) == ["1 곡", "1 곡"])
        #expect(smart.listenYear.map(\.title) == ["2026년 청취", "2025년 청취"])
        #expect(smart.listenYear.map(\.subtitle) == ["2 곡", "1 곡"])
    }

    @Test("장르 폴더는 이름순, 별점 폴더는 높은 점수부터")
    func genreAndRatingFolders() {
        // Given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 2),
        ]

        // When
        let smart = folders.smartFolders(for: items)

        // Then
        #expect(smart.genre.map(\.title) == ["dream-pop", "shoegaze"])
        #expect(smart.genre.map(\.subtitle) == ["2 곡", "1 곡"])
        #expect(smart.rating.map(\.title) == ["★★★★☆", "★★☆☆☆"])
    }

    @Test("월 경계: UTC 3월 31일 20시는 한국 시간 4월이다")
    func monthBoundaryUsesCalendarOffset() {
        // Given
        let items = [makeItem(id: "1", listenDate: utc(2026, 3, 31, hour: 20))]

        // When
        let contents = folders.contents(of: .listenYear(2026), in: items)

        // Then
        #expect(contents.folders?.map(\.title) == ["04월"])
        #expect(contents.folders?.map(\.type) == [.listenMonth(year: 2026, month: 4)])
    }

    @Test("월 폴더 안은 주차로 나뉜다")
    func weekFolders() {
        // Given (한국 시간 2026-08-01 토 = 1주차, 08-02 일 = 2주차)
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 1, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "3", listenDate: utc(2026, 8, 3, hour: 1)),
        ]

        // When
        let contents = folders.contents(of: .listenMonth(year: 2026, month: 8), in: items)

        // Then
        #expect(contents.folders?.map(\.title) == ["1주차", "2주차"])
        #expect(contents.folders?.map(\.subtitle) == ["1 곡", "2 곡"])
    }

    @Test("주차 폴더는 그 주의 항목을 돌려준다")
    func weekContents() {
        // Given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 8, 2, hour: 1)),
            makeItem(id: "2", listenDate: utc(2026, 8, 1, hour: 1)),
        ]

        // When
        let contents = folders.contents(of: .listenWeek(year: 2026, month: 8, week: 2), in: items)

        // Then
        #expect(contents.items?.map(\.id.rawValue) == ["1"])
    }

    @Test("발매일이 없는 항목은 발매 월 폴더에서 빠진다")
    func releaseMonthSkipsMissingDates() {
        let items = [
            makeItem(id: "1", releaseDate: utc(2024, 5, 10)),
            makeItem(id: "2"),
        ]
        let contents = folders.contents(of: .releaseYear(2024), in: items)
        #expect(contents.folders?.map(\.title) == ["05월"])
    }

    @Test("장르·별점 폴더는 바로 항목 목록이다")
    func genreAndRatingContents() {
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 4),
        ]
        #expect(folders.contents(of: .genre(id: "shoegaze"), in: items).items?.map(\.id.rawValue) == ["1"])
        #expect(folders.contents(of: .rating(4), in: items).items?.map(\.id.rawValue) == ["1", "2"])
    }
}
