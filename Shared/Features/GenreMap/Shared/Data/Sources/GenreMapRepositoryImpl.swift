import SharedDomain
import SharedGenreMapDomain
import SharedInfrastructure

@MainActor
public final class GenreMapRepositoryImpl: GenreMapRepository {
    private let client: BackendClient

    public init(transport: any HTTPTransport) {
        self.client = BackendClient(transport: transport)
    }

    public func genreMap() async throws(BackendError) -> [GenreMapNode] {
        let body = try await client.send(HTTPRequest(method: .get, path: "/api/v1/genres/map"), as: GenreMapBody.self)
        return body.genres.map(\.domain)
    }
}
