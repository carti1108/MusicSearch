import SharedCommonDomain
import SharedCrateDomain
import SharedCrateTesting
import Testing

private let shoegaze = CrateGenre(id: "shoegaze", displayName: "Shoegaze")

@MainActor
struct FetchGenreCrateUseCaseTests {
    @Test func 음악앱으로애플뮤직을골랐을때_크레이트를요청하면_그앱으로조회하는지() async throws {
        // given
        let crate = GenreCrate(genre: shoegaze, albums: [], tracks: [CrateTrack(id: "t1", title: "Alison", artist: "Slowdive")])
        let repository = FakeCrateRepository(crate: .success(crate))
        let useCase = FetchGenreCrateUseCaseImpl(
            repository: repository, musicAppPreference: StubMusicAppPreference(selectedApp: .appleMusic)
        )

        // when
        let result = try await useCase.execute(genreID: "shoegaze")

        // then
        #expect(result == crate)
        #expect(repository.lastRequest?.genreID == "shoegaze")
        #expect(repository.lastRequest?.app == .appleMusic)
    }

    @Test func 청음가능한곡이없을때_크레이트를요청하면_서버오류를그대로던지는지() async {
        // given
        let useCase = FetchGenreCrateUseCaseImpl(
            repository: FakeCrateRepository(crate: .failure(.tracksUnavailable(message: "없음"))),
            musicAppPreference: StubMusicAppPreference(selectedApp: .spotify)
        )

        // when / then
        await #expect(throws: BackendError.tracksUnavailable(message: "없음")) {
            try await useCase.execute(genreID: "shoegaze")
        }
    }
}
