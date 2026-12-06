/// 요청을 보내고 응답을 받는 일만 한다. 플랫폼이 구현한다(iOS는 URLSession).
/// 상태 코드가 오류여도 응답을 받았으면 던지지 않는다. 해석은 API 클라이언트가 한다.
@MainActor
public protocol HTTPTransport: AnyObject {
    func send(_ request: HTTPRequest) async throws(HTTPTransportError) -> HTTPResponse
}
