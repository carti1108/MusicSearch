import Foundation
import SharedArchiveData
import SharedArchiveDomain
import SharedTesting
import Testing

@MainActor
@Suite("GenreSuggestionRepositoryImpl")
struct GenreSuggestionRepositoryImplTests {
    @Test("장르 제안은 JSON 본문으로 POST하고 결과를 디코딩한다")
    func suggestsGenres() async throws {
        // Given
        let transport = StubTransport([response(200, """
        {"suggestedGenres":[{"id":"shoegaze","displayName":"Shoegaze","categoryId":"rock"}]}
        """)])

        // When
        let suggestions = try await GenreSuggestionRepositoryImpl(transport: transport).suggestGenres(title: "Alison \"live\"", artist: "Slowdive")

        // Then
        let request = try #require(transport.requests.first)
        #expect(request.method == .post)
        #expect(request.path == "/api/v1/genres/suggest")
        #expect(request.headers == ["Content-Type": "application/json"])
        let body = try JSONDecoder().decode([String: String].self, from: Data(try #require(request.body).utf8))
        #expect(body == ["title": "Alison \"live\"", "artist": "Slowdive"])
        #expect(suggestions == [GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock")])
    }
}
