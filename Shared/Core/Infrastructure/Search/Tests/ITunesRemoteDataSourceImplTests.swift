import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchData
import SharedSearchInfrastructure
import SharedTimeTesting
import Testing

private let songJSON = """
{"resultCount":1,"results":[
 {"wrapperType":"track","kind":"song","artistId":528315,"trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive",
  "collectionName":"Souvlaki","artworkUrl100":"https://a/100.jpg","previewUrl":"https://p/1.m4a",
  "releaseDate":"1993-06-01T07:00:00Z","primaryGenreName":"Alternative"}
]}
"""

private let emptyJSON = #"{"resultCount":0,"results":[]}"#

@MainActor
private func makeRemote(_ transport: StubTransport, sleeper: ManualSleeper = ManualSleeper()) -> ITunesRemoteDataSourceImpl {
    let start = ContinuousClock.now
    return ITunesRemoteDataSourceImpl(transport: transport, sleeper: sleeper) { start + sleeper.now }
}

extension ITunesRemoteDataSourceImpl {
    fileprivate func search(_ term: String) async throws(ITunesRemoteError) -> ITunesBody {
        try await search(term: term, entity: .song, limit: 20, country: "us")
    }

    /// 서로 다른 검색어로 `count`번 검색한다.
    fileprivate func searchDistinctTerms(_ count: Int) async throws(ITunesRemoteError) {
        for number in 0..<count { _ = try await search("\(number)") }
    }
}

@MainActor
struct ITunesRemoteDataSourceImplTests {
    @Test func 검색어에공백이있을때_검색하면_퍼센트인코딩한search경로로요청하고디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, songJSON)])

        // when
        let body = try await makeRemote(transport).search(term: "slow dive", entity: .song, limit: 20, country: "jp")

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/search?term=slow%20dive&entity=song&limit=20&country=jp")])
        #expect(body.results.map(\.trackId) == [101])
        #expect(body.results.map(\.artistId) == [528315])
        #expect(body.results.map(\.collectionName) == ["Souvlaki"])
    }

    @Test func 앨범ID로_조회하면_lookup경로로요청하는지() async throws {
        // given
        let transport = StubTransport([response(200, #"{"resultCount":0,"results":[]}"#)])

        // when
        _ = try await makeRemote(transport).lookup(id: "55", entity: .song, limit: 200, country: "us")

        // then
        #expect(transport.requests.map(\.path) == ["/lookup?id=55&entity=song&limit=200&country=us"])
    }

    @Test(arguments: [
        (Result<HTTPResponse, HTTPTransportError>.failure(.unreachable), ITunesRemoteError.unreachable),
        (.failure(.cancelled), .cancelled),
        (response(400, "bad"), .unsupportedRegion),
        (response(403, ""), .rateLimited),
        (response(429, ""), .rateLimited),
        (response(503, ""), .badStatus),
        (response(200, "{"), .malformedResponse),
    ])
    func 전송이나응답이실패했을때_검색하면_원격오류로나누는지(result: Result<HTTPResponse, HTTPTransportError>, expected: ITunesRemoteError) async {
        // given
        let transport = StubTransport([result])

        // when / then
        await #expect(throws: expected) {
            try await makeRemote(transport).search(term: "x", entity: .song, limit: 20, country: "us")
        }
    }

    @Test func 일분에20번보냈을때_미리듣기검색뒤아티스트조회를하면_같은한도로기다리는지() async throws {
        // given
        let transport = StubTransport(Array(repeating: response(200, emptyJSON), count: 21))
        let sleeper = ManualSleeper()
        let remote = makeRemote(transport, sleeper: sleeper)
        try await remote.searchDistinctTerms(20)

        // when
        let lookup = Task { try await remote.lookup(id: "528315", entity: .album, limit: 200, country: "us") }
        await runCurrent()
        await sleeper.advance(by: .seconds(59))

        // then
        #expect(transport.requests.count == 20)
        lookup.cancel()
    }

    @Test func 한도때문에기다릴때_1분이지나면_요청을보내는지() async throws {
        // given
        let transport = StubTransport(Array(repeating: response(200, emptyJSON), count: 21))
        let sleeper = ManualSleeper()
        let remote = makeRemote(transport, sleeper: sleeper)
        try await remote.searchDistinctTerms(20)
        let lookup = Task { try await remote.lookup(id: "528315", entity: .album, limit: 200, country: "us") }
        await runCurrent()

        // when
        await sleeper.advance(by: .seconds(60))
        _ = try await lookup.value

        // then
        #expect(transport.requests.last?.path == "/lookup?id=528315&entity=album&limit=200&country=us")
        #expect(transport.requests.count == 21)
    }

    @Test func 한도때문에기다릴때_취소하면_보내지않고취소오류인지() async throws {
        // given
        let transport = StubTransport(Array(repeating: response(200, emptyJSON), count: 21))
        let remote = makeRemote(transport)
        try await remote.searchDistinctTerms(20)
        let waiting = Task { try await remote.search("late") }
        await runCurrent()

        // when
        waiting.cancel()
        let result = await waiting.result

        // then
        #expect(throws: ITunesRemoteError.cancelled) { try result.get() }
        #expect(transport.requests.count == 20)
    }

    @Test func 같은검색을이미했을때_다시검색하면_요청하지않고받은결과를주는지() async throws {
        // given
        let transport = StubTransport([response(200, songJSON)])
        let remote = makeRemote(transport)
        _ = try await remote.search("alison")

        // when
        let body = try await remote.search("alison")

        // then
        #expect(transport.requests.count == 1)
        #expect(body.results.map(\.trackId) == [101])
    }

    @Test func 한도를채웠을때_이미한검색을다시하면_기다리지않는지() async throws {
        // given
        let transport = StubTransport(Array(repeating: response(200, emptyJSON), count: 20))
        let remote = makeRemote(transport)
        try await remote.searchDistinctTerms(20)

        // when
        var isFinished = false
        let cached = Task {
            _ = try await remote.search("0")
            isFinished = true
        }
        await runCurrent()

        // then
        #expect(isFinished)
        cached.cancel()
    }

    @Test func 검색이실패했을때_다시검색하면_새로요청하는지() async throws {
        // given
        let transport = StubTransport([response(403, ""), response(200, songJSON)])
        let remote = makeRemote(transport)
        _ = try? await remote.search("alison")

        // when
        let body = try await remote.search("alison")

        // then
        #expect(body.results.map(\.trackId) == [101])
    }

    @Test func 캐시가100건으로찼을때_새로검색하면_가장오래된결과만지우는지() async throws {
        // given
        let transport = StubTransport(Array(repeating: response(200, emptyJSON), count: 102))
        let sleeper = ManualSleeper()
        let remote = makeRemote(transport, sleeper: sleeper)
        for batch in 0..<5 {
            for number in 0..<20 { _ = try await remote.search("\(batch * 20 + number)") }
            await sleeper.advance(by: .seconds(60))
        }

        // when
        _ = try await remote.search("new")
        _ = try await remote.search("1")
        _ = try await remote.search("0")

        // then
        #expect(transport.requests.suffix(2).map(\.path) == [
            "/search?term=new&entity=song&limit=20&country=us", "/search?term=0&entity=song&limit=20&country=us",
        ])
    }
}
