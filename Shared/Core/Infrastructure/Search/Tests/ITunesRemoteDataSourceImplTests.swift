import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchData
import SharedSearchInfrastructure
import Testing

private let songJSON = """
{"resultCount":1,"results":[
 {"wrapperType":"track","kind":"song","trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive",
  "collectionName":"Souvlaki","artworkUrl100":"https://a/100.jpg","previewUrl":"https://p/1.m4a",
  "releaseDate":"1993-06-01T07:00:00Z","primaryGenreName":"Alternative"}
]}
"""

@MainActor
struct ITunesRemoteDataSourceImplTests {
    @Test func 검색어에공백이있을때_검색하면_퍼센트인코딩한search경로로요청하고디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, songJSON)])

        // when
        let body = try await ITunesRemoteDataSourceImpl(transport: transport).search(term: "slow dive", entity: .song, limit: 20, country: "jp")

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/search?term=slow%20dive&entity=song&limit=20&country=jp")])
        #expect(body.results.map(\.trackId) == [101])
        #expect(body.results.map(\.collectionName) == ["Souvlaki"])
    }

    @Test func 앨범ID로_조회하면_lookup경로로요청하는지() async throws {
        // given
        let transport = StubTransport([response(200, #"{"resultCount":0,"results":[]}"#)])

        // when
        _ = try await ITunesRemoteDataSourceImpl(transport: transport).lookup(id: "55", entity: .song, limit: 200, country: "us")

        // then
        #expect(transport.requests.map(\.path) == ["/lookup?id=55&entity=song&limit=200&country=us"])
    }

    @Test(arguments: [
        (Result<HTTPResponse, HTTPTransportError>.failure(.unreachable), ITunesRemoteError.unreachable),
        (.failure(.cancelled), .cancelled),
        (response(400, "bad"), .unsupportedRegion),
        (response(503, ""), .badStatus),
        (response(200, "{"), .malformedResponse),
    ])
    func 전송이나응답이실패했을때_검색하면_원격오류로나누는지(result: Result<HTTPResponse, HTTPTransportError>, expected: ITunesRemoteError) async {
        // given
        let transport = StubTransport([result])

        // when / then
        await #expect(throws: expected) {
            try await ITunesRemoteDataSourceImpl(transport: transport).search(term: "x", entity: .song, limit: 20, country: "us")
        }
    }
}
