/// 고른 음악 앱으로 열 기록(ARC-023). `platformIDs`는 기록에 저장된 앱별 ID다(예: `itunes`, `spotify`).
public struct ListenTarget: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case song
        case album
    }

    public let kind: Kind
    public let title: String
    public let artist: String
    public let platformIDs: [String: String]

    public init(kind: Kind, title: String, artist: String, platformIDs: [String: String]) {
        self.kind = kind
        self.title = title
        self.artist = artist
        self.platformIDs = platformIDs
    }
}

extension MusicApp {
    /// 그 앱의 ID가 있으면 곡·앨범 화면, 없으면 `제목 아티스트` 검색 화면(ARC-023).
    /// 제목과 아티스트가 모두 비면 열 것이 없어 `nil`이다.
    public func listenLink(for target: ListenTarget) -> TrackLink? {
        let query = [target.title, target.artist].map(\.trimmedSpaces).filter { !$0.isEmpty }.joined(separator: " ")
        guard !query.isEmpty else { return nil }
        let rule = linkRule
        if let id = target.platformIDs[rule.platformKey], !id.isEmpty {
            return TrackLink(url: rule.itemURL(kind: target.kind, id: id), kind: .track)
        }
        return TrackLink(url: rule.searchURL(query: URLComponentEncoding.encode(query)), kind: .search)
    }

    /// 앱을 늘릴 때는 규칙 하나를 더한다.
    private var linkRule: any MusicAppLinkRule {
        switch self {
        case .spotify: SpotifyLinkRule()
        case .appleMusic: AppleMusicLinkRule()
        }
    }
}

/// 앱 하나의 링크 규칙. 곡·앨범 주소와 검색 주소를 만든다.
private protocol MusicAppLinkRule {
    /// 기록의 `platformIDs`에서 이 앱 ID를 찾는 키.
    var platformKey: String { get }
    func itemURL(kind: ListenTarget.Kind, id: String) -> String
    /// `query`는 이미 인코딩된 값이다.
    func searchURL(query: String) -> String
}

private struct SpotifyLinkRule: MusicAppLinkRule {
    let platformKey = "spotify"

    func itemURL(kind: ListenTarget.Kind, id: String) -> String {
        switch kind {
        case .song: "https://open.spotify.com/track/\(id)"
        case .album: "https://open.spotify.com/album/\(id)"
        }
    }

    func searchURL(query: String) -> String { "https://open.spotify.com/search/\(query)" }
}

/// 국가 코드 없는 주소는 Apple Music이 사용자 지역 주소로 넘긴다.
private struct AppleMusicLinkRule: MusicAppLinkRule {
    let platformKey = "itunes"

    func itemURL(kind: ListenTarget.Kind, id: String) -> String {
        switch kind {
        case .song: "https://music.apple.com/song/\(id)"
        case .album: "https://music.apple.com/album/\(id)"
        }
    }

    func searchURL(query: String) -> String { "https://music.apple.com/search?term=\(query)" }
}

/// 경로·쿼리 어디에 넣어도 되도록 영문자·숫자·`-._~` 밖의 바이트를 모두 `%XX`로 바꾼다(공백은 `%20`).
enum URLComponentEncoding {
    private static let hexDigits = Array("0123456789ABCDEF")

    static func encode(_ value: String) -> String {
        var result = ""
        for byte in value.utf8 {
            if isUnreserved(byte) {
                result.append(Character(Unicode.Scalar(byte)))
            } else {
                result.append("%")
                result.append(hexDigits[Int(byte >> 4)])
                result.append(hexDigits[Int(byte & 0x0F)])
            }
        }
        return result
    }

    private static func isUnreserved(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"):
            true
        case UInt8(ascii: "-"), UInt8(ascii: "."), UInt8(ascii: "_"), UInt8(ascii: "~"):
            true
        default:
            false
        }
    }
}

private extension String {
    var trimmedSpaces: String {
        let scalars = unicodeScalars
        guard let start = scalars.firstIndex(where: { !$0.properties.isWhitespace }),
              let end = scalars.lastIndex(where: { !$0.properties.isWhitespace }) else { return "" }
        return String(scalars[start...end])
    }
}
