/// 기기 저장소에 담는 아카이브 기록 하나(ARC-019). 저장 엔진과 도메인을 모르는 값만 둔다.
/// 시각은 1970-01-01 00:00 UTC부터의 초다.
public struct ArchiveItemRecordDTO: Equatable, Sendable {
    public let id: String
    public let kind: String
    public let title: String
    public let artist: String
    public let genreIDs: [String]
    public let tags: [String]
    public let rating: Double
    public let memo: String?
    public let listenDateSince1970: Double
    public let releaseDateSince1970: Double?
    public let albumID: String?
    public let highlightTrackTitles: [String]
    public let platformIDs: [String: String]
    public let artworkURL: String?
    public let coverImage: [UInt8]?
    public let label: String
    public let albumTitle: String?
    public let distributor: String?
    public let albumType: String?
    public let checkIDs: [String]
    public let sampleArtist: String?
    public let sampleTitle: String?
    public let discoveryOriginTitle: String?
    public let discoveryOriginArtist: String?
    public let discoveryClue: String?

    public init(
        id: String,
        kind: String,
        title: String,
        artist: String,
        genreIDs: [String] = [],
        tags: [String] = [],
        rating: Double,
        memo: String? = nil,
        listenDateSince1970: Double,
        releaseDateSince1970: Double? = nil,
        albumID: String? = nil,
        highlightTrackTitles: [String] = [],
        platformIDs: [String: String] = [:],
        artworkURL: String? = nil,
        coverImage: [UInt8]? = nil,
        label: String = "",
        albumTitle: String? = nil,
        distributor: String? = nil,
        albumType: String? = nil,
        checkIDs: [String] = [],
        sampleArtist: String? = nil,
        sampleTitle: String? = nil,
        discoveryOriginTitle: String? = nil,
        discoveryOriginArtist: String? = nil,
        discoveryClue: String? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.artist = artist
        self.genreIDs = genreIDs
        self.tags = tags
        self.rating = rating
        self.memo = memo
        self.listenDateSince1970 = listenDateSince1970
        self.releaseDateSince1970 = releaseDateSince1970
        self.albumID = albumID
        self.highlightTrackTitles = highlightTrackTitles
        self.platformIDs = platformIDs
        self.artworkURL = artworkURL
        self.coverImage = coverImage
        self.label = label
        self.albumTitle = albumTitle
        self.distributor = distributor
        self.albumType = albumType
        self.checkIDs = checkIDs
        self.sampleArtist = sampleArtist
        self.sampleTitle = sampleTitle
        self.discoveryOriginTitle = discoveryOriginTitle
        self.discoveryOriginArtist = discoveryOriginArtist
        self.discoveryClue = discoveryClue
    }
}
