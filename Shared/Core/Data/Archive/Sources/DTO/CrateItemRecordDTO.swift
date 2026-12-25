/// 기기 저장소에 담는 크레이트의 곡 하나(DIG-004). 저장 엔진과 도메인을 모르는 값만 둔다.
public struct CrateItemRecordDTO: Equatable, Sendable {
    public let id: String
    public let title: String
    public let artist: String
    public let albumTitle: String?
    public let artworkURL: String?
    /// 1970-01-01부터의 일수. 시간대에 따라 날짜가 밀리지 않는다.
    public let releaseDay: Int?
    public let platformIDs: [String: String]
    public let discoveryOriginTitle: String
    public let discoveryOriginArtist: String
    public let discoveryClue: String
    /// 1970-01-01 00:00 UTC부터의 초.
    public let addedAtSince1970: Double

    public init(
        id: String,
        title: String,
        artist: String,
        albumTitle: String? = nil,
        artworkURL: String? = nil,
        releaseDay: Int? = nil,
        platformIDs: [String: String] = [:],
        discoveryOriginTitle: String,
        discoveryOriginArtist: String,
        discoveryClue: String,
        addedAtSince1970: Double
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.albumTitle = albumTitle
        self.artworkURL = artworkURL
        self.releaseDay = releaseDay
        self.platformIDs = platformIDs
        self.discoveryOriginTitle = discoveryOriginTitle
        self.discoveryOriginArtist = discoveryOriginArtist
        self.discoveryClue = discoveryClue
        self.addedAtSince1970 = addedAtSince1970
    }
}
