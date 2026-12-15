/// 백엔드 오류(COM-008). `message`는 서버가 준 한국어 기본 문구다.
public enum BackendError: Error, Equatable, Sendable {
    case invalidRequest(message: String)
    case genreNotFound(message: String)
    case tracksUnavailable(message: String)
    /// 곡·앨범 검색 출처 호출 실패(ARC-010, ADR-0025).
    case searchUnavailable(message: String)
    case internalError(message: String)
    case notFound(message: String)
    /// 응답을 받지 못했다.
    case unreachable
    case cancelled
    /// 본문을 읽을 수 없거나 모르는 오류 코드다.
    case malformedResponse

    /// 서버 쪽 문제라 다시 시도하거나 저장해 둔 데이터로 대신할 수 있는 오류.
    public var isServerSideFailure: Bool {
        switch self {
        case .unreachable, .tracksUnavailable, .searchUnavailable, .internalError: true
        case .invalidRequest, .genreNotFound, .notFound, .cancelled, .malformedResponse: false
        }
    }
}
