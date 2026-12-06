import Foundation
import SharedArchiveData
import SharedArchiveInfrastructure
import SharedBackendInfrastructure
import SharedNetworkTesting
import Testing

@MainActor
struct GenreSuggestionRemoteDataSourceImplTests {
    @Test func 서버가제안을돌려줄때_장르제안을요청하면_JSON본문으로POST하고결과를디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"suggestedGenres":[{"id":"shoegaze","displayName":"Shoegaze","categoryId":"rock"}]}
        """)])

        // when
        let body = try await GenreSuggestionRemoteDataSourceImpl(client: BackendClient(transport: transport))
            .suggestGenres(SuggestRequestBody(title: "Alison \"live\"", artist: "Slowdive"))

        // then
        let request = try #require(transport.requests.first)
        #expect(request.method == .post)
        #expect(request.path == "/api/v1/genres/suggest")
        #expect(request.headers == ["Content-Type": "application/json"])
        let sent = try JSONDecoder().decode([String: String].self, from: Data(try #require(request.body).utf8))
        #expect(sent == ["title": "Alison \"live\"", "artist": "Slowdive"])
        #expect(body.suggestedGenres.map(\.id) == ["shoegaze"])
    }
}
