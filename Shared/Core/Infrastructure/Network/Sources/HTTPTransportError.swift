/// 응답을 받지 못한 전송 오류. 상태 코드 오류는 응답으로 돌려주고 여기에 넣지 않는다.
public enum HTTPTransportError: Error, Equatable, Sendable {
    /// 부른 Task가 취소됐다.
    case cancelled
    /// 응답을 받지 못했다(연결 실패, 시간 초과).
    case unreachable
}
