/// 하트로 바로 저장·삭제한 결과(ARC-003-D). 화면은 바뀔 때마다 토스트와 햅틱을 낸다.
public struct SearchHeartFeedback: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case saved
        case removed
    }

    public let kind: Kind
    /// 같은 종류가 이어져도 새 알림으로 보이게 하는 번호.
    public let sequence: Int

    public init(kind: Kind, sequence: Int) {
        self.kind = kind
        self.sequence = sequence
    }
}
