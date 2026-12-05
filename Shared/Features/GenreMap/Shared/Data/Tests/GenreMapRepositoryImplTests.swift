import SharedDomain
import SharedGenreMapData
import SharedGenreMapDomain
import SharedInfrastructure
import SharedTesting
import Testing

@MainActor
struct GenreMapRepositoryImplTests {
    @Test func 서버가장르맵을돌려줄때_장르맵을요청하면_노드로디코딩하는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"genres":[{"id":"dream-pop","displayName":"Dream Pop","categoryId":"rock","x":-0.25,"y":0.5,
        "parentIds":["alternative-rock"],"neighborIds":["shoegaze","ambient-pop"]}]}
        """)])

        // when
        let nodes = try await GenreMapRepositoryImpl(transport: transport).genreMap()

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/api/v1/genres/map")])
        #expect(nodes == [GenreMapNode(
            id: "dream-pop", displayName: "Dream Pop", categoryId: "rock", x: -0.25, y: 0.5,
            parentIds: ["alternative-rock"], neighborIds: ["shoegaze", "ambient-pop"]
        )])
    }

    @Test(arguments: [
        (400, "INVALID_REQUEST", BackendError.invalidRequest(message: "m")),
        (404, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
        (502, "TRACKS_UNAVAILABLE", BackendError.tracksUnavailable(message: "m")),
        (500, "INTERNAL_ERROR", BackendError.internalError(message: "m")),
        (404, "NOT_FOUND", BackendError.notFound(message: "m")),
        // HTTP 상태가 아니라 code를 따른다
        (500, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
    ])
    func 서버가오류본문을돌려줄때_장르맵을요청하면_본문의code로오류를나누는지(status: Int, code: String, expected: BackendError) async {
        // given
        let transport = StubTransport([response(status, #"{"code":"\#(code)","message":"m"}"#)])

        // when / then
        await #expect(throws: expected) {
            try await GenreMapRepositoryImpl(transport: transport).genreMap()
        }
    }

    @Test func 오류본문의code를읽을수없을때_5xx는internalError그밖은malformedResponse인지() async {
        // when / then
        await #expect(throws: BackendError.internalError(message: "")) {
            try await GenreMapRepositoryImpl(transport: StubTransport([response(503, "<html>")])).genreMap()
        }
        await #expect(throws: BackendError.malformedResponse) {
            try await GenreMapRepositoryImpl(transport: StubTransport([response(418, #"{"code":"TEAPOT","message":"m"}"#)])).genreMap()
        }
    }

    @Test func 전송이실패하거나성공응답이깨졌을때_해당오류를던지는지() async {
        // when / then
        await #expect(throws: BackendError.unreachable) {
            try await GenreMapRepositoryImpl(transport: StubTransport([.failure(.unreachable)])).genreMap()
        }
        await #expect(throws: BackendError.cancelled) {
            try await GenreMapRepositoryImpl(transport: StubTransport([.failure(.cancelled)])).genreMap()
        }
        await #expect(throws: BackendError.malformedResponse) {
            try await GenreMapRepositoryImpl(transport: StubTransport([response(200, #"{"genres":"#)])).genreMap()
        }
    }
}
