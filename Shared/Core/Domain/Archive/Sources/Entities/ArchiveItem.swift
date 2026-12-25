import SharedCommonDomain

/// 곡·앨범 연결 아카이브 항목(ARC-019, ADR-0015). 기존 `ArchivedTrack` 필드를 모두 담는다.
public struct ArchiveItem: Equatable, Identifiable, Sendable {
    public let id: ArchiveItemID
    public let kind: ArchiveKind
    public let title: String
    public let artist: String
    /// 세부장르 ID(ARC-015).
    public let genreIDs: [String]
    /// 커스텀 태그(ARC-017).
    public let tags: [String]
    public let rating: Double
    public let memo: String?
    public let listenDate: Timestamp
    public let releaseDate: Timestamp?
    /// 곡이 속한 앨범 항목. 단독 곡이면 nil.
    public let albumID: ArchiveItemID?
    /// 앨범 항목의 하이라이트 수록곡 제목.
    public let highlightTrackTitles: [String]
    public private(set) var platformIDs: [String: String]
    /// iTunes 등 외부 이미지 주소(ADR-0018).
    public let artworkURL: String?
    /// 기존 데이터의 저장된 커버 이미지 바이트.
    public let coverImage: [UInt8]?
    public let label: String
    public let albumTitle: String?
    public let distributor: String?
    public let albumType: String?
    /// 켠 체크 항목(ARC-022). 지운 항목의 ID가 남아 있을 수 있고, 목록에 없는 ID는 무시한다.
    public let checkIDs: Set<ChecklistItemID>
    /// 사용자가 적은 샘플 원곡(DIG-007). 없으면 nil.
    public let sampleSource: SampleSource?
    /// 디깅으로 찾은 기록의 발견 경로(DIG-005). 디깅을 거치지 않은 기록은 nil.
    public let discoveryPath: DiscoveryPath?

    public init(
        id: ArchiveItemID,
        kind: ArchiveKind,
        title: String,
        artist: String,
        genreIDs: [String] = [],
        tags: [String] = [],
        rating: Double,
        memo: String? = nil,
        listenDate: Timestamp,
        releaseDate: Timestamp? = nil,
        albumID: ArchiveItemID? = nil,
        highlightTrackTitles: [String] = [],
        platformIDs: [String: String] = [:],
        artworkURL: String? = nil,
        coverImage: [UInt8]? = nil,
        label: String = "",
        albumTitle: String? = nil,
        distributor: String? = nil,
        albumType: String? = nil,
        checkIDs: Set<ChecklistItemID> = [],
        sampleSource: SampleSource? = nil,
        discoveryPath: DiscoveryPath? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.artist = artist
        self.genreIDs = genreIDs
        self.tags = tags
        self.rating = rating
        self.memo = memo
        self.listenDate = listenDate
        self.releaseDate = releaseDate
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
        self.sampleSource = sampleSource
        self.discoveryPath = discoveryPath
    }

    /// 외부 발매와 연결한 기록(DIG-006-E). 이미 있는 다른 플랫폼 ID는 그대로 둔다.
    public func linked(to link: ReleaseLink) -> ArchiveItem {
        var item = self
        item.platformIDs.merge(link.platformIDs) { _, new in new }
        return item
    }
}

extension Array where Element == ArchiveItem {
    /// 앨범 항목에 연결된 곡(저장 순서 유지).
    public func tracks(linkedTo album: ArchiveItem) -> [ArchiveItem] {
        filter { $0.kind == .track && $0.albumID == album.id }
    }

    /// 세부장르의 대표작(MAP-001): 평점이 가장 높은 기록, 같으면 최근에 들은 것.
    public func representative(inGenre genreID: String) -> ArchiveItem? {
        filter { $0.genreIDs.contains(genreID) }
            .max { ($0.rating, $0.listenDate) < ($1.rating, $1.listenDate) }
    }
}
