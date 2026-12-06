import SharedNetworkInfrastructure

/// 정해 둔 응답을 순서대로 돌려주고 받은 요청을 기록한다.
@MainActor
public final class StubTransport: HTTPTransport {
    public private(set) var requests: [HTTPRequest] = []
    private var results: [Result<HTTPResponse, HTTPTransportError>]

    public init(_ results: [Result<HTTPResponse, HTTPTransportError>]) {
        self.results = results
    }

    public func send(_ request: HTTPRequest) async throws(HTTPTransportError) -> HTTPResponse {
        requests.append(request)
        guard !results.isEmpty else { throw .unreachable }
        return try results.removeFirst().get()
    }
}

public func response(_ status: Int, _ body: String) -> Result<HTTPResponse, HTTPTransportError> {
    .success(HTTPResponse(status: status, body: Array(body.utf8)))
}
