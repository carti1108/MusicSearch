import SharedCommonDomain
import SharedNetworkInfrastructure

/// `Back/` API 공통 호출. 전송 오류와 오류 본문의 `code`를 `BackendError`로 바꾼다(COM-008).
@MainActor
public final class BackendClient {
    private let transport: any HTTPTransport

    public init(transport: any HTTPTransport) {
        self.transport = transport
    }

    public func send<Body: Decodable>(_ request: HTTPRequest, as type: Body.Type) async throws(BackendError) -> Body {
        let response: HTTPResponse
        do {
            response = try await transport.send(request)
        } catch {
            switch error {
            case .cancelled: throw BackendError.cancelled
            case .unreachable: throw BackendError.unreachable
            }
        }
        guard (200..<300).contains(response.status) else { throw Self.error(from: response) }
        guard let body = JSONCoding.decode(type, from: response.body) else { throw BackendError.malformedResponse }
        return body
    }

    private static let serverErrorStatuses = 500..<600

    private static func error(from response: HTTPResponse) -> BackendError {
        guard let body = JSONCoding.decode(ErrorBody.self, from: response.body) else {
            return serverErrorStatuses.contains(response.status) ? .internalError(message: "") : .malformedResponse
        }
        switch body.code {
        case "INVALID_REQUEST": return .invalidRequest(message: body.message)
        case "GENRE_NOT_FOUND": return .genreNotFound(message: body.message)
        case "TRACKS_UNAVAILABLE": return .tracksUnavailable(message: body.message)
        case "SEARCH_UNAVAILABLE": return .searchUnavailable(message: body.message)
        case "INTERNAL_ERROR": return .internalError(message: body.message)
        case "NOT_FOUND": return .notFound(message: body.message)
        default: return .malformedResponse
        }
    }
}
