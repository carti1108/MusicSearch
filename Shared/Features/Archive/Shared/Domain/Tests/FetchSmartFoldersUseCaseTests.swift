import SharedArchiveDomain
import SharedArchiveTesting
import Testing

@Suite("FetchSmartFoldersUseCase")
struct FetchSmartFoldersUseCaseTests {
    /// 한국 시간(UTC+9)
    private func useCase(_ items: [ArchiveItem]) -> FetchSmartFoldersUseCaseImpl {
        FetchSmartFoldersUseCaseImpl(
            repository: InMemoryArchiveRepository(items: items),
            calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600)
        )
    }

    @Test("발매·청취 연도 폴더는 최신 연도부터, 발매일이 없는 항목은 발매 폴더에서 빠진다")
    func yearFolders() async throws {
        // Given
        let items = [
            makeItem(id: "1", listenDate: utc(2026, 3, 1), releaseDate: utc(2024, 5, 1)),
            makeItem(id: "2", listenDate: utc(2025, 3, 1), releaseDate: utc(2026, 1, 1)),
            makeItem(id: "3", listenDate: utc(2026, 4, 1)),
        ]

        // When
        let smart = try await useCase(items).execute()

        // Then
        #expect(smart.releaseYear.map(\.title) == ["2026년 발매", "2024년 발매"])
        #expect(smart.releaseYear.map(\.subtitle) == ["1 곡", "1 곡"])
        #expect(smart.listenYear.map(\.title) == ["2026년 청취", "2025년 청취"])
        #expect(smart.listenYear.map(\.subtitle) == ["2 곡", "1 곡"])
    }

    @Test("장르 폴더는 이름순, 별점 폴더는 높은 점수부터")
    func genreAndRatingFolders() async throws {
        // Given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"], rating: 4.5),
            makeItem(id: "2", genreIDs: ["dream-pop"], rating: 2),
        ]

        // When
        let smart = try await useCase(items).execute()

        // Then
        #expect(smart.genre.map(\.title) == ["dream-pop", "shoegaze"])
        #expect(smart.genre.map(\.subtitle) == ["2 곡", "1 곡"])
        #expect(smart.rating.map(\.title) == ["★★★★☆", "★★☆☆☆"])
    }
}
