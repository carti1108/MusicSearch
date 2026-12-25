import SharedArchiveDomain

/// 출처마다 다르게 적는 이름을 대소문자·공백을 무시하고 비교한다(COM-009-H, DIG-006-C).
enum CatalogName {
    /// 쉼표 앞 첫 이름. Spotify 기록은 `Daft Punk, Pharrell Williams`처럼 여러 명을 잇는다.
    static func mainArtist(_ artist: String) -> String {
        String(artist.split(separator: ",", maxSplits: 1).first ?? Substring(artist))
    }

    static func isSameTitle(_ lhs: String, _ rhs: String) -> Bool {
        key(lhs) == key(rhs)
    }

    /// 첫 아티스트만 비교한다.
    static func isSameArtist(_ lhs: String, _ rhs: String) -> Bool {
        key(mainArtist(lhs)) == key(mainArtist(rhs))
    }

    /// 기록은 ` - Single`, ` - EP`를 떼고 저장하므로 뗀 이름끼리 비교한다.
    static func isSameAlbum(_ lhs: String, _ rhs: String) -> Bool {
        key(ReleaseType.removingSuffix(from: lhs)) == key(ReleaseType.removingSuffix(from: rhs))
    }

    private static func key(_ text: String) -> String {
        text.lowercased().filter { !$0.isWhitespace }
    }
}
