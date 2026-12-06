@testable import SharedArchiveData
import SharedArchiveDomain
import SharedCommonDomain
import Testing

@MainActor
private final class FakeGenreSuggestionRemoteDataSource: GenreSuggestionRemoteDataSource {
    private(set) var requests: [SuggestRequestBody] = []
    private let body: SuggestBody

    init(body: SuggestBody) {
        self.body = body
    }

    func suggestGenres(_ request: SuggestRequestBody) async throws(BackendError) -> SuggestBody {
        requests.append(request)
        return body
    }
}

@MainActor
struct GenreSuggestionRepositoryImplTests {
    @Test func 원격이제안을돌려줄때_장르제안을요청하면_제목과아티스트로묻고도메인으로바꾸는지() async throws {
        // given
        let remote = FakeGenreSuggestionRemoteDataSource(body: SuggestBody(suggestedGenres: [
            .init(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock"),
        ]))

        // when
        let suggestions = try await GenreSuggestionRepositoryImpl(remote: remote).suggestGenres(title: "Alison", artist: "Slowdive")

        // then
        #expect(remote.requests.map(\.title) == ["Alison"])
        #expect(remote.requests.map(\.artist) == ["Slowdive"])
        #expect(suggestions == [GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock")])
    }
}
