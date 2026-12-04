/// 데이터 계층이 쓰는 요청. 값 타입이라 테스트가 통째로 비교한다.
public struct HTTPRequest: Equatable, Sendable {
    public enum Method: String, Equatable, Sendable {
        case get = "GET"
        case post = "POST"
        case patch = "PATCH"
        case delete = "DELETE"
    }

    public let method: Method
    /// 서버 주소를 뺀 경로(`/api/v1/genres/map`). 주소는 플랫폼의 전송 구현이 붙인다.
    public let path: String
    /// 공유 코드는 표준 표기(`Content-Type`)로 넣는다. 대소문자 구분 없는 비교는 하지 않는다.
    public let headers: [String: String]
    /// UTF-8 텍스트(JSON)만 싣는다.
    public let body: String?

    public init(method: Method, path: String, headers: [String: String] = [:], body: String? = nil) {
        self.method = method
        self.path = path
        self.headers = headers
        self.body = body
    }

    /// 헤더 하나를 더하거나 바꾼 새 요청.
    public func setting(header name: String, to value: String) -> HTTPRequest {
        var headers = headers
        headers[name] = value
        return HTTPRequest(method: method, path: path, headers: headers, body: body)
    }
}

/// 본문은 바이트 배열이다. `Data`를 쓰지 않아 Foundation 없이 만들 수 있다.
public struct HTTPResponse: Equatable, Sendable {
    public let status: Int
    public let body: [UInt8]

    public init(status: Int, body: [UInt8]) {
        self.status = status
        self.body = body
    }
}

/// 응답을 받지 못한 전송 오류. 상태 코드 오류는 응답으로 돌려주고 여기에 넣지 않는다.
public enum HTTPTransportError: Error, Equatable, Sendable {
    /// 부른 Task가 취소됐다.
    case cancelled
    /// 응답을 받지 못했다(연결 실패, 시간 초과).
    case unreachable
}

/// 요청을 보내고 응답을 받는 일만 한다. 플랫폼이 구현한다(iOS는 URLSession).
/// 상태 코드가 오류여도 응답을 받았으면 던지지 않는다. 해석은 API 클라이언트가 한다.
@MainActor
public protocol HTTPTransport: AnyObject {
    func send(_ request: HTTPRequest) async throws(HTTPTransportError) -> HTTPResponse
}
