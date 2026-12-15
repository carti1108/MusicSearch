import SharedBackendInfrastructure
import SharedCommonDomain
import SharedNetworkInfrastructure
import SharedNetworkTesting
import Testing

private struct EmptyBody: Decodable {}

private let request = HTTPRequest(method: .get, path: "/api/v1/genres/map")

@MainActor
struct BackendClientTests {
    @Test(arguments: [
        (400, "INVALID_REQUEST", BackendError.invalidRequest(message: "m")),
        (404, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
        (502, "TRACKS_UNAVAILABLE", BackendError.tracksUnavailable(message: "m")),
        (502, "SEARCH_UNAVAILABLE", BackendError.searchUnavailable(message: "m")),
        (500, "INTERNAL_ERROR", BackendError.internalError(message: "m")),
        (404, "NOT_FOUND", BackendError.notFound(message: "m")),
        // HTTP 상태가 아니라 code를 따른다
        (500, "GENRE_NOT_FOUND", BackendError.genreNotFound(message: "m")),
    ])
    func 서버가오류본문을돌려줄때_요청하면_본문의code로오류를나누는지(status: Int, code: String, expected: BackendError) async {
        // given
        let transport = StubTransport([response(status, #"{"code":"\#(code)","message":"m"}"#)])

        // when / then
        await #expect(throws: expected) {
            try await BackendClient(transport: transport).send(request, as: EmptyBody.self)
        }
    }

    @Test func 오류본문의code를읽을수없을때_5xx는internalError그밖은malformedResponse인지() async {
        // when / then
        await #expect(throws: BackendError.internalError(message: "")) {
            try await BackendClient(transport: StubTransport([response(503, "<html>")])).send(request, as: EmptyBody.self)
        }
        await #expect(throws: BackendError.malformedResponse) {
            try await BackendClient(transport: StubTransport([response(418, #"{"code":"TEAPOT","message":"m"}"#)]))
                .send(request, as: EmptyBody.self)
        }
    }

    @Test func 전송이실패하거나성공응답이깨졌을때_해당오류를던지는지() async {
        // when / then
        await #expect(throws: BackendError.unreachable) {
            try await BackendClient(transport: StubTransport([.failure(.unreachable)])).send(request, as: EmptyBody.self)
        }
        await #expect(throws: BackendError.cancelled) {
            try await BackendClient(transport: StubTransport([.failure(.cancelled)])).send(request, as: EmptyBody.self)
        }
        await #expect(throws: BackendError.malformedResponse) {
            try await BackendClient(transport: StubTransport([response(200, #"{"genres":"#)])).send(request, as: [Int].self)
        }
    }
}
