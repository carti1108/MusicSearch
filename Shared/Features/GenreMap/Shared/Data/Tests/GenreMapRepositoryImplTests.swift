import SharedDomain
import SharedGenreMapData
import SharedGenreMapDomain
import SharedInfrastructure
import SharedTesting
import Testing

@MainActor
@Suite("GenreMapRepositoryImpl")
struct GenreMapRepositoryImplTests {
    @Test("장르 맵을 디코딩한다")
    func decodesGenreMap() async throws {
        // Given
        let transport = StubTransport([response(200, """
        {"genres":[{"id":"dream-pop","displayName":"Dream Pop","categoryId":"rock","x":-0.25,"y":0.5,
        "parentIds":["alternative-rock"],"neighborIds":["shoegaze","ambient-pop"]}]}
        """)])

        // When
        let nodes = try await GenreMapRepositoryImpl(transport: transport).genreMap()

        // Then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/api/v1/genres/map")])
        #expect(nodes == [GenreMapNode(
            id: "dream-pop", displayName: "Dream Pop", categoryId: "rock", x: -0.25, y: 0.5,
            parentIds: ["alternative-rock"], neighborIds: ["shoegaze", "ambient-pop"]
        )])
    }

    @Test("오류는 본문의 code로 나눈다(COM-008)", arguments: [
        (400, "INVALID_REQUEST", BackendError.invalidRequest(message: "m")),
        (404, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
        (502, "TRACKS_UNAVAILABLE", BackendError.tracksUnavailable(message: "m")),
        (500, "INTERNAL_ERROR", BackendError.internalError(message: "m")),
        (404, "NOT_FOUND", BackendError.notFound(message: "m")),
        // HTTP 상태가 아니라 code를 따른다
        (500, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
    ])
    func mapsErrorCodes(status: Int, code: String, expected: BackendError) async {
        let transport = StubTransport([response(status, #"{"code":"\#(code)","message":"m"}"#)])
        await #expect(throws: expected) {
            try await GenreMapRepositoryImpl(transport: transport).genreMap()
        }
    }

    @Test("code를 읽을 수 없으면 5xx는 internalError, 그 밖은 malformedResponse")
    func unreadableErrorBody() async {
        await #expect(throws: BackendError.internalError(message: "")) {
            try await GenreMapRepositoryImpl(transport: StubTransport([response(503, "<html>")])).genreMap()
        }
        await #expect(throws: BackendError.malformedResponse) {
            try await GenreMapRepositoryImpl(transport: StubTransport([response(418, #"{"code":"TEAPOT","message":"m"}"#)])).genreMap()
        }
    }

    @Test("전송 오류와 깨진 성공 응답")
    func transportAndDecodingFailures() async {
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
