/// 기록의 아티스트 글자를 참여 아티스트로 나누고 같은 아티스트를 가리는 규칙(ARC-024).
public enum ArtistName {
    /// `feat.`·`ft.`·`featuring` 앞뒤(여는 괄호 포함). `&`·`x`·`and`는 팀 이름일 수 있어 나누지 않는다.
    /// `Regex`가 Sendable이 아니라 쓸 때마다 만든다.
    private static var featuring: Regex<Substring> { #/\s*[(\[]?\s*\b(?:feat\.|ft\.|featuring)\s+/#.ignoresCase() }
    /// 백엔드가 Spotify 아티스트 여러 명을 이을 때 쓰는 구분자.
    private static let separator = ", "
    private static let closingBrackets: Set<Character> = [")", "]"]

    /// 참여 아티스트 이름들. 적힌 표기를 그대로 두고 앞뒤 공백과 닫는 괄호만 뺀다.
    public static func split(_ raw: String) -> [String] {
        raw.replacing(featuring, with: separator)
            .split(separator: separator)
            .map { trimmed(String($0)) }
            .filter { !$0.isEmpty }
    }

    /// 같은 아티스트를 가리는 키. 대소문자와 공백 차이를 무시한다.
    public static func key(_ name: String) -> String {
        name.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// 기록 하나의 참여 아티스트 키. 같은 아티스트가 두 번 적혀도 한 번만 담는다.
    static func keys(of item: ArchiveItem) -> Set<String> {
        Set(split(item.artist).map(key))
    }

    private static func trimmed(_ name: String) -> String {
        let body = name.drop { $0.isWhitespace }
        let end = body.lastIndex { !$0.isWhitespace && !closingBrackets.contains($0) }
        return end.map { String(body[...$0]) } ?? ""
    }
}
