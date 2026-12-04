import SharedArchiveDomain
import SharedDomain
import SharedInfrastructure

@MainActor
public final class GenreSuggestionRepositoryImpl: GenreSuggestionRepository {
    private let client: BackendClient

    public init(transport: any HTTPTransport) {
        self.client = BackendClient(transport: transport)
    }

    public func suggestGenres(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion] {
        guard let json = JSONCoding.encode(SuggestRequestBody(title: title, artist: artist)) else {
            throw BackendError.malformedResponse
        }
        let request = HTTPRequest(
            method: .post,
            path: "/api/v1/genres/suggest",
            headers: ["Content-Type": "application/json"],
            body: json
        )
        return try await client.send(request, as: SuggestBody.self).suggestedGenres.map(\.domain)
    }
}
