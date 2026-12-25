/// 사용자가 직접 적은 샘플 원곡(DIG-007). 두 칸 중 하나만 적을 수도 있고, 적지 않은 칸은 빈 문자열이다.
public struct SampleSource: Equatable, Sendable {
    public let artist: String
    public let title: String

    /// 앞뒤 공백을 뺀다. 두 칸이 모두 비면 샘플 원곡이 없는 것이라 `nil`이다.
    public init?(artist: String, title: String) {
        self.artist = Self.trimmed(artist)
        self.title = Self.trimmed(title)
        if self.artist.isEmpty, self.title.isEmpty { return nil }
    }

    private static func trimmed(_ text: String) -> String {
        let body = text.drop(while: \.isWhitespace)
        guard let end = body.lastIndex(where: { !$0.isWhitespace }) else { return "" }
        return String(body[...end])
    }
}
