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

/// 기록을 열 수 있는 음악 서비스(ARC-023). 설정 선택지(`MusicApp`, SET-002)보다 넓다.
/// `allCases` 순서가 `다른 앱에서 듣기` 메뉴 순서다.
public enum ListenService: Hashable, Sendable, CaseIterable {
    case spotify
    case appleMusic
    case youtubeMusic
    case melon

    /// 고른 앱을 뺀 나머지 서비스(`다른 앱에서 듣기` 메뉴).
    public static func others(than app: MusicApp) -> [ListenService] {
        allCases.filter { $0 != app.listenService }
    }

    /// 그 서비스의 ID가 있으면 곡·앨범 화면, 없으면 `제목 아티스트` 검색 화면.
    /// 제목과 아티스트가 모두 비면 열 것이 없어 `nil`이다.
    public func listenLink(for target: ListenTarget) -> TrackLink? {
        let query = [target.title, target.artist].map(\.trimmedSpaces).filter { !$0.isEmpty }.joined(separator: " ")
        guard !query.isEmpty else { return nil }
        let rule = linkRule
        if let item = rule.itemURL, let key = rule.platformKey,
           let id = target.platformIDs[key], !id.isEmpty {
            return TrackLink(url: item(target.kind, id), kind: .track)
        }
        return TrackLink(url: rule.searchURL(URLComponentEncoding.encode(query)), kind: .search)
    }

    /// 서비스를 늘릴 때는 규칙 하나를 더한다.
    private var linkRule: MusicAppLinkRule {
        switch self {
        case .spotify: .spotify
        case .appleMusic: .appleMusic
        case .youtubeMusic: .youtubeMusic
        case .melon: .melon
        }
    }
}

extension MusicApp {
    /// 설정에서 고른 앱에 해당하는 서비스.
    public var listenService: ListenService {
        switch self {
        case .spotify: .spotify
        case .appleMusic: .appleMusic
        }
    }

    /// 고른 앱으로 여는 링크(ARC-023).
    public func listenLink(for target: ListenTarget) -> TrackLink? {
        listenService.listenLink(for: target)
    }
}

/// 서비스 하나의 링크 규칙. 곡·앨범 주소(ID로 열 수 있는 서비스만)와 검색 주소를 만든다.
private struct MusicAppLinkRule {
    /// 기록의 `platformIDs`에서 이 서비스 ID를 찾는 키.
    let platformKey: String?
    let itemURL: (@Sendable (ListenTarget.Kind, String) -> String)?
    /// 인자는 이미 인코딩된 검색어다.
    let searchURL: @Sendable (String) -> String

    static let spotify = MusicAppLinkRule(
        platformKey: "spotify",
        itemURL: { kind, id in
            switch kind {
            case .song: "https://open.spotify.com/track/\(id)"
            case .album: "https://open.spotify.com/album/\(id)"
            }
        },
        searchURL: { "https://open.spotify.com/search/\($0)" }
    )

    /// 국가 코드 없는 주소는 Apple Music이 사용자 지역 주소로 넘긴다.
    static let appleMusic = MusicAppLinkRule(
        platformKey: "itunes",
        itemURL: { kind, id in
            switch kind {
            case .song: "https://music.apple.com/song/\(id)"
            case .album: "https://music.apple.com/album/\(id)"
            }
        },
        searchURL: { "https://music.apple.com/search?term=\($0)" }
    )

    /// 기록에 YouTube Music ID가 없어 검색만 한다. 앱 링크가 모든 경로를 받는다.
    static let youtubeMusic = MusicAppLinkRule(
        platformKey: nil,
        itemURL: nil,
        searchURL: { "https://music.youtube.com/search?q=\($0)" }
    )

    /// 멜론 앱 링크는 `/link/*`만 받아 검색은 모바일 웹으로 열린다.
    static let melon = MusicAppLinkRule(
        platformKey: nil,
        itemURL: nil,
        searchURL: { "https://m2.melon.com/search/index.htm?kwd=\($0)" }
    )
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
