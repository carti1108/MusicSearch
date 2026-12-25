import SharedArchiveDomain

/// 발견 경로 글자(DIG-005-E). 고칠 수 없는 값이라 한 줄로만 보인다.
extension DiscoveryPath {
    static let displayTitle = "발견 경로"

    var displayText: String { "\(originTitle) · \(originArtist) → \(clue)" }

    /// 화살표를 기호 이름으로 읽지 않게 풀어 쓴다.
    var accessibilityText: String { "\(Self.displayTitle), \(originTitle), \(originArtist)에서 \(clue)" }
}
