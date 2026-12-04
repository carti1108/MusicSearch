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
