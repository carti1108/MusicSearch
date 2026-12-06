/// 1970-01-01 00:00 UTC부터의 초. Foundation `Date` 대신 쓴다.
public struct Timestamp: Comparable, Hashable, Sendable {
    public let secondsSince1970: Double

    public init(secondsSince1970: Double) {
        self.secondsSince1970 = secondsSince1970
    }

    public static func < (lhs: Timestamp, rhs: Timestamp) -> Bool {
        lhs.secondsSince1970 < rhs.secondsSince1970
    }
}
