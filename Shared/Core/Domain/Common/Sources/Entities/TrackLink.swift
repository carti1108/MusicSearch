/// 고른 음악 앱에서 여는 링크. `search`는 곡을 못 찾아 검색 화면으로 여는 링크다.
public struct TrackLink: Equatable, Sendable {
    public enum Kind: String, Equatable, Sendable {
        case track
        case search
    }

    public let url: String
    public let kind: Kind

    public init(url: String, kind: Kind) {
        self.url = url
        self.kind = kind
    }
}
