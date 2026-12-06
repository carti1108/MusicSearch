import SharedBackendInfrastructure
import SharedCommonDomain
import SharedCrateData
import SharedNetworkInfrastructure

@MainActor
public final class CrateRemoteDataSourceImpl: CrateRemoteDataSource {
    private let client: BackendClient

    public init(client: BackendClient) {
        self.client = client
    }

    public func crate(genreID: String, app: MusicApp) async throws(BackendError) -> CrateBody {
        let path = "/api/v1/genres/\(percentEncoded(genreID))/crate?app=\(percentEncoded(app.apiValue))"
        return try await client.send(HTTPRequest(method: .get, path: path), as: CrateBody.self)
    }
}
