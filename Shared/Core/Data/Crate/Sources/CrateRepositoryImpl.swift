import SharedCommonDomain
import SharedCrateDomain

@MainActor
public final class CrateRepositoryImpl: CrateRepository {
    private let remote: any CrateRemoteDataSource

    public init(remote: any CrateRemoteDataSource) {
        self.remote = remote
    }

    public func crate(genreID: String, app: MusicApp) async throws(BackendError) -> GenreCrate {
        try await remote.crate(genreID: genreID, app: app).domain
    }
}
