import SharedCommonDomain

/// 크레이트에 담은 곡의 ID. 아카이브 기록 ID와 섞이지 않게 따로 둔다.
public struct CrateItemID: Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// 크레이트에 담을 곡의 정보.
public struct CrateTrack: Equatable, Sendable {
    public let title: String
    public let artist: String
    public let albumTitle: String?
    public let artworkURL: String?
    public let releaseDate: CivilDate?
    public let platformIDs: [String: String]

    public init(
        title: String,
        artist: String,
        albumTitle: String? = nil,
        artworkURL: String? = nil,
        releaseDate: CivilDate? = nil,
        platformIDs: [String: String] = [:]
    ) {
        self.title = title
        self.artist = artist
        self.albumTitle = albumTitle
        self.artworkURL = artworkURL
        self.releaseDate = releaseDate
        self.platformIDs = platformIDs
    }
}

/// 크레이트에 담은 곡(DIG-004). 기록이 아니라서 아카이브 목록·폴더·통계에 넣지 않는다(DIG-004-G).
public struct CrateItem: Equatable, Identifiable, Sendable {
    public let id: CrateItemID
    public let track: CrateTrack
    public let discoveryPath: DiscoveryPath
    public let addedAt: Timestamp

    public init(id: CrateItemID, track: CrateTrack, discoveryPath: DiscoveryPath, addedAt: Timestamp) {
        self.id = id
        self.track = track
        self.discoveryPath = discoveryPath
        self.addedAt = addedAt
    }
}

/// 크레이트 목록의 한 줄.
public struct CrateEntry: Equatable, Identifiable, Sendable {
    public let item: CrateItem
    /// 같은 곡이 아카이브에 있다. 화면이 "기록됨"으로 보인다(DIG-004-I).
    public let isRecorded: Bool

    public var id: CrateItemID { item.id }

    public init(item: CrateItem, isRecorded: Bool) {
        self.item = item
        self.isRecorded = isRecorded
    }
}

extension ArchiveRecordKey {
    /// 크레이트의 곡이 가리키는 기록(ARC-003-A). 크레이트 안의 같은 곡도 이 열쇠로 가린다(DIG-004-H).
    public init(track: CrateTrack) {
        self.init(kind: .track, title: track.title, artist: track.artist, albumTitle: track.albumTitle)
    }
}
