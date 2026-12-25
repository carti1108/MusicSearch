import SharedArchiveDomain

/// 발견 경로 글자(DIG-005-E). 고칠 수 없는 값이라 한 줄로만 보인다.
extension DiscoveryPath {
    static let displayTitle = "발견 경로"

    var displayText: String { "\(originParts.joined(separator: " · ")) → \(clue)" }

    /// 화살표를 기호 이름으로 읽지 않게 풀어 쓴다.
    var accessibilityText: String { "\(Self.displayTitle), \(originParts.joined(separator: ", "))에서 \(clue)" }

    /// 장르 지도에서 시작한 경로는 아티스트가 비어 있다(DIG-005-A).
    private var originParts: [String] { [originTitle, originArtist].filter { !$0.isEmpty } }
}
