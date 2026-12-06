import SharedArchiveData
import SharedBackendInfrastructure
import SharedCommonDomain
import SharedNetworkInfrastructure

@MainActor
public final class GenreSuggestionRemoteDataSourceImpl: GenreSuggestionRemoteDataSource {
    private let client: BackendClient

    public init(client: BackendClient) {
        self.client = client
    }

    public func suggestGenres(_ request: SuggestRequestBody) async throws(BackendError) -> SuggestBody {
        guard let json = JSONCoding.encode(request) else { throw BackendError.malformedResponse }
        let httpRequest = HTTPRequest(
            method: .post,
            path: "/api/v1/genres/suggest",
            headers: ["Content-Type": "application/json"],
            body: json
        )
        return try await client.send(httpRequest, as: SuggestBody.self)
    }
}
