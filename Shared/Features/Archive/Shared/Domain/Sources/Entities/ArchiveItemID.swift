/// 아카이브 항목 ID. 새 ID는 플랫폼이 만들어 넘긴다(iOS는 UUID 문자열).
public struct ArchiveItemID: Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
