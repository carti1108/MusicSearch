import SharedCommonDomain
import SharedGenreMapDomain

@MainActor
public final class GenreMapRepositoryImpl: GenreMapRepository {
    private let remote: any GenreMapRemoteDataSource

    public init(remote: any GenreMapRemoteDataSource) {
        self.remote = remote
    }

    public func genreMap() async throws(BackendError) -> [GenreMapNode] {
        try await remote.genreMap().genres.map(\.domain)
    }
}
