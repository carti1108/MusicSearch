import SharedArchiveDomain
import SharedCommonDomain

@MainActor
public final class GenreSuggestionRepositoryImpl: GenreSuggestionRepository {
    private let remote: any GenreSuggestionRemoteDataSource

    public init(remote: any GenreSuggestionRemoteDataSource) {
        self.remote = remote
    }

    public func suggestGenres(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion] {
        try await remote.suggestGenres(SuggestRequestBody(title: title, artist: artist)).suggestedGenres.map(\.domain)
    }
}
