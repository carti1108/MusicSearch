import Foundation
import SharedNetworkInfrastructure

/// Shared 전송 포트의 URLSession 구현. 요청 경로 앞에 서버 주소를 붙인다.
/// 응답을 받으면 상태 코드와 관계없이 돌려주고, 받지 못했을 때만 던진다.
@MainActor
public final class HTTPTransportImpl: HTTPTransport {
    private let baseURL: URL
    private let session: URLSession

    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    public func send(_ request: HTTPRequest) async throws(HTTPTransportError) -> HTTPResponse {
        guard let url = URL(string: baseURL.absoluteString + request.path) else { throw .unreachable }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        request.headers.forEach { urlRequest.setValue($0.value, forHTTPHeaderField: $0.key) }
        urlRequest.httpBody = request.body.map { Data($0.utf8) }

        do {
            let (data, response) = try await session.data(for: urlRequest)
            guard let http = response as? HTTPURLResponse else { throw HTTPTransportError.unreachable }
            return HTTPResponse(status: http.statusCode, body: [UInt8](data))
        } catch let error as URLError where error.code == .cancelled {
            throw .cancelled
        } catch is CancellationError {
            throw .cancelled
        } catch {
            throw .unreachable
        }
    }
}
