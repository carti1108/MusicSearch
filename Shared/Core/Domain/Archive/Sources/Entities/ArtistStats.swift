/// 많이 들은 아티스트 통계(ARC-024).
public struct ArtistStats: Equatable, Sendable {
    /// 전체 기록 수(곡·앨범).
    public let totalCount: Int
    /// 가장 많이 기록한 장르. 건수가 같으면 ID 이름순으로 앞선 장르, 없으면 nil.
    public let topGenreID: String?
    /// 기록 수가 많은 순 → 최근에 들은 순 → 이름 순.
    public let artists: [ArtistStat]

    public var artistCount: Int { artists.count }

    public init(items: [ArchiveItem]) {
        totalCount = items.count
        topGenreID = ArchiveOverview(items: items).topGenreID
        artists = Self.rank(items)
    }

    private static func rank(_ items: [ArchiveItem]) -> [ArtistStat] {
        var counts: [String: Int] = [:]
        var latest: [String: ArchiveItem] = [:]
        for item in items {
            for key in ArtistName.keys(of: item) {
                counts[key, default: 0] += 1
                if let current = latest[key], current.listenDate >= item.listenDate { continue }
                latest[key] = item
            }
        }
        return counts.compactMap { key, count in
            latest[key].map { ArtistStat(key: key, displayName: displayName(of: key, in: $0), count: count, latestItem: $0) }
        }
        .sorted(by: ArtistStat.ranksBefore)
    }

    /// 가장 최근 기록에 적힌 표기.
    private static func displayName(of key: String, in item: ArchiveItem) -> String {
        ArtistName.split(item.artist).first { ArtistName.key($0) == key } ?? key
    }
}

/// 아티스트 한 명의 기록 수.
public struct ArtistStat: Equatable, Identifiable, Sendable {
    /// 같은 아티스트를 가리는 키(`ArtistName.key`).
    public let key: String
    public let displayName: String
    public let count: Int
    /// 가장 최근에 들은 기록. 대표 아트워크에 쓴다.
    public let latestItem: ArchiveItem

    public var id: String { key }

    public init(key: String, displayName: String, count: Int, latestItem: ArchiveItem) {
        self.key = key
        self.displayName = displayName
        self.count = count
        self.latestItem = latestItem
    }

    static func ranksBefore(_ lhs: ArtistStat, _ rhs: ArtistStat) -> Bool {
        if lhs.count != rhs.count { return lhs.count > rhs.count }
        if lhs.latestItem.listenDate != rhs.latestItem.listenDate { return lhs.latestItem.listenDate > rhs.latestItem.listenDate }
        return lhs.key < rhs.key
    }
}
