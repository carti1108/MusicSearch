import SharedBackendInfrastructure
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchData
import SharedSearchInfrastructure
import Testing

@MainActor
struct SearchRemoteDataSourceImplTests {
    @Test func 검색어에공백과기호가있을때_곡을검색하면_인코딩한경로로요청하고디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"tracks":[{"id":"t1","title":"Alison","artist":"Slowdive","albumId":"a1","albumTitle":"Souvlaki",
          "artworkUrl":"https://i/a.jpg","releaseDate":"1993-05-17"}]}
        """)])

        // when
        let body = try await SearchRemoteDataSourceImpl(client: BackendClient(transport: transport))
            .searchTracks(query: "slow dive & co", market: "KR")

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/api/v1/search/tracks?q=slow%20dive%20%26%20co&market=KR")])
        #expect(body.tracks.map(\.id) == ["t1"])
    }

    @Test func 앨범을검색하면_albums경로로요청하고수록곡수까지디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"albums":[{"id":"a1","title":"Souvlaki","artist":"Slowdive","artworkUrl":null,"releaseDate":"1993",
          "trackCount":10,"albumType":"album"}]}
        """)])

        // when
        let body = try await SearchRemoteDataSourceImpl(client: BackendClient(transport: transport))
            .searchAlbums(query: "souvlaki", market: "US")

        // then
        #expect(transport.requests.map(\.path) == ["/api/v1/search/albums?q=souvlaki&market=US"])
        #expect(body.albums.map(\.trackCount) == [10])
    }

    @Test func 앨범ID로_수록곡을요청하면_앨범수록곡경로로요청하는지() async throws {
        // given
        let transport = StubTransport([response(200, #"{"tracks":[{"id":"t1","title":"Alison","artist":"Slowdive"}]}"#)])

        // when
        let body = try await SearchRemoteDataSourceImpl(client: BackendClient(transport: transport))
            .albumTracks(albumID: "a1", market: "US")

        // then
        #expect(transport.requests.map(\.path) == ["/api/v1/search/albums/a1/tracks?market=US"])
        #expect(body.tracks.map(\.title) == ["Alison"])
    }
}
