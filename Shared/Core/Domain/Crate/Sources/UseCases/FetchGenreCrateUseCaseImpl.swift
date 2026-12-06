import SharedCommonDomain

@MainActor
public final class FetchGenreCrateUseCaseImpl: FetchGenreCrateUseCase {
    private let repository: any CrateRepository
    private let musicAppPreference: any MusicAppPreference

    public init(repository: any CrateRepository, musicAppPreference: any MusicAppPreference) {
        self.repository = repository
        self.musicAppPreference = musicAppPreference
    }

    public func execute(genreID: String) async throws(BackendError) -> GenreCrate {
        try await repository.crate(genreID: genreID, app: musicAppPreference.selectedApp)
    }
}
