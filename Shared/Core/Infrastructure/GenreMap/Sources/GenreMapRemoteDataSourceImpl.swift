import SharedBackendInfrastructure
import SharedCommonDomain
import SharedGenreMapData
import SharedNetworkInfrastructure

@MainActor
public final class GenreMapRemoteDataSourceImpl: GenreMapRemoteDataSource {
    private let client: BackendClient

    public init(client: BackendClient) {
        self.client = client
    }

    public func genreMap() async throws(BackendError) -> GenreMapBody {
        try await client.send(HTTPRequest(method: .get, path: "/api/v1/genres/map"), as: GenreMapBody.self)
    }
}
