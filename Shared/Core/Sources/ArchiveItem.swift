/// 아카이브 항목 ID. 새 ID는 플랫폼이 만들어 넘긴다(iOS는 UUID 문자열).
public struct ArchiveItemID: Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// 1970-01-01 00:00 UTC부터의 초. Foundation `Date` 대신 쓴다.
public struct Timestamp: Comparable, Hashable, Sendable {
    public let secondsSince1970: Double

    public init(secondsSince1970: Double) {
        self.secondsSince1970 = secondsSince1970
    }

    public static func < (lhs: Timestamp, rhs: Timestamp) -> Bool {
        lhs.secondsSince1970 < rhs.secondsSince1970
    }
}

/// 아카이브 단위(ARC-019).
public enum ArchiveKind: String, Hashable, Sendable {
    case track
    case album
}

/// 곡 전개 평가 3요소(ARC-002). 기본값은 모두 false.
public struct TrackProgression: Equatable, Sendable {
    public let isIntroGood: Bool
    public let isGoodUntilMiddle: Bool
    public let isGoodUntilEnd: Bool

    public init(isIntroGood: Bool = false, isGoodUntilMiddle: Bool = false, isGoodUntilEnd: Bool = false) {
        self.isIntroGood = isIntroGood
        self.isGoodUntilMiddle = isGoodUntilMiddle
        self.isGoodUntilEnd = isGoodUntilEnd
    }
}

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
    /// 세부장르의 대표 기준작. 세부장르당 여러 개 허용.
    public let isAnchor: Bool
    /// 곡이 속한 앨범 항목. 단독 곡이면 nil.
    public let albumID: ArchiveItemID?
    /// 앨범 항목의 하이라이트 수록곡 제목.
    public let highlightTrackTitles: [String]
    public let platformIDs: [String: String]
    /// iTunes 등 외부 이미지 주소(ADR-0018).
    public let artworkURL: String?
    /// 기존 데이터의 저장된 커버 이미지 바이트.
    public let coverImage: [UInt8]?
    public let label: String
    public let albumTitle: String?
    public let distributor: String?
    public let albumType: String?
    public let progression: TrackProgression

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
        isAnchor: Bool = false,
        albumID: ArchiveItemID? = nil,
        highlightTrackTitles: [String] = [],
        platformIDs: [String: String] = [:],
        artworkURL: String? = nil,
        coverImage: [UInt8]? = nil,
        label: String = "",
        albumTitle: String? = nil,
        distributor: String? = nil,
        albumType: String? = nil,
        progression: TrackProgression = TrackProgression()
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
        self.isAnchor = isAnchor
        self.albumID = albumID
        self.highlightTrackTitles = highlightTrackTitles
        self.platformIDs = platformIDs
        self.artworkURL = artworkURL
        self.coverImage = coverImage
        self.label = label
        self.albumTitle = albumTitle
        self.distributor = distributor
        self.albumType = albumType
        self.progression = progression
    }
}

extension Array where Element == ArchiveItem {
    /// 앨범 항목에 연결된 곡(저장 순서 유지).
    public func tracks(linkedTo album: ArchiveItem) -> [ArchiveItem] {
        filter { $0.kind == .track && $0.albumID == album.id }
    }

    /// 세부장르의 기준점 항목(저장 순서 유지).
    public func anchors(inGenre genreID: String) -> [ArchiveItem] {
        filter { $0.isAnchor && $0.genreIDs.contains(genreID) }
    }
}
