import SharedCrateDomain
import SharedDomain
import SharedInfrastructure

@MainActor
public final class CrateRepositoryImpl: CrateRepository {
    private let client: BackendClient

    public init(transport: any HTTPTransport) {
        self.client = BackendClient(transport: transport)
    }

    public func crate(genreID: String, app: MusicApp) async throws(BackendError) -> GenreCrate {
        let path = "/api/v1/genres/\(percentEncoded(genreID))/crate?app=\(percentEncoded(app.apiValue))"
        return try await client.send(HTTPRequest(method: .get, path: path), as: CrateBody.self).domain
    }
}
