import Foundation
import IOSPlatform
import SharedNetworkInfrastructure
import Testing

/// URLSession 전송. 응답을 받으면 상태 코드와 관계없이 돌려주고, 받지 못하면 전송 오류다.
@MainActor
@Suite(.serialized)
final class HTTPTransportImplTests {
    private let transport: HTTPTransportImpl

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        transport = HTTPTransportImpl(baseURL: URL(string: "http://localhost:8080")!, session: URLSession(configuration: configuration))
    }

    deinit {
        StubURLProtocol.reset()
    }

    @Test func 서버가응답할때_요청을보내면_주소와메서드와헤더와본문을실어보내는지() async throws {
        // given
        StubURLProtocol.respond(status: 200, body: "ok")
        let request = HTTPRequest(method: .post, path: "/api/v1/genres/suggest?q=a", headers: ["Content-Type": "application/json"], body: "{}")

        // when
        _ = try await transport.send(request)

        // then
        let sent = try #require(StubURLProtocol.lastRequest)
        #expect(sent.url?.absoluteString == "http://localhost:8080/api/v1/genres/suggest?q=a")
        #expect(sent.httpMethod == "POST")
        #expect(sent.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(StubURLProtocol.lastBody == Data("{}".utf8))
    }

    @Test func 서버가404를줄때_요청을보내면_던지지않고상태와본문을돌려주는지() async throws {
        // given
        StubURLProtocol.respond(status: 404, body: "missing")

        // when
        let response = try await transport.send(HTTPRequest(method: .get, path: "/x"))

        // then
        #expect(response == HTTPResponse(status: 404, body: Array("missing".utf8)))
    }

    @Test func 연결이실패할때_요청을보내면_연결불가오류를던지는지() async {
        // given
        StubURLProtocol.fail(with: URLError(.cannotConnectToHost))

        // when / then
        await #expect(throws: HTTPTransportError.unreachable) {
            try await self.transport.send(HTTPRequest(method: .get, path: "/x"))
        }
    }

    @Test func 요청이취소될때_요청을보내면_취소오류를던지는지() async {
        // given
        StubURLProtocol.fail(with: URLError(.cancelled))

        // when / then
        await #expect(throws: HTTPTransportError.cancelled) {
            try await self.transport.send(HTTPRequest(method: .get, path: "/x"))
        }
    }
}

/// 네트워크 없이 정해 둔 응답을 돌려주는 URLProtocol. 테스트가 직렬로 돌아 공유 상태를 쓴다.
final class StubURLProtocol: URLProtocol, @unchecked Sendable {
    private enum Outcome {
        case response(status: Int, body: Data)
        case failure(URLError)
    }

    nonisolated(unsafe) private static var outcome: Outcome = .response(status: 200, body: Data())
    nonisolated(unsafe) static var lastRequest: URLRequest?
    nonisolated(unsafe) static var lastBody: Data?

    static func respond(status: Int, body: String) { outcome = .response(status: status, body: Data(body.utf8)) }
    static func fail(with error: URLError) { outcome = .failure(error) }

    static func reset() {
        outcome = .response(status: 200, body: Data())
        lastRequest = nil
        lastBody = nil
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequest = request
        Self.lastBody = request.httpBody ?? request.httpBodyStream.map(Self.read)
        switch Self.outcome {
        case let .response(status, body):
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        case let .failure(error):
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    private static func read(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 1_024)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count > 0 else { break }
            data.append(buffer, count: count)
        }
        return data
    }
}
