import SharedBackendInfrastructure
import SharedGenreMapInfrastructure
import SharedNetworkInfrastructure
import SharedNetworkTesting
import Testing

@MainActor
struct GenreMapRemoteDataSourceImplTests {
    @Test func 서버가장르맵을돌려줄때_장르맵을요청하면_노드로디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"genres":[{"id":"dream-pop","displayName":"Dream Pop","categoryId":"rock","x":-0.25,"y":0.5,
        "parentIds":["alternative-rock"],"neighborIds":["shoegaze","ambient-pop"]}]}
        """)])

        // when
        let body = try await GenreMapRemoteDataSourceImpl(client: BackendClient(transport: transport)).genreMap()

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/api/v1/genres/map")])
        #expect(body.genres.map(\.id) == ["dream-pop"])
        #expect(body.genres.map(\.x) == [-0.25])
        #expect(body.genres.map(\.neighborIds) == [["shoegaze", "ambient-pop"]])
    }
}
