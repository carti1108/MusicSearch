import SharedArchiveDomain

/// 통계 탭 상태(ARC-024).
public enum StatsViewState: Equatable, Sendable {
    case loading
    /// 기록이 0건. [아카이브로 이동]을 보인다.
    case empty
    case ranked(StatsSummary)
}

/// 요약 줄과 순위.
public struct StatsSummary: Equatable, Sendable {
    public let totalCount: Int
    public let artistCount: Int
    /// 가장 많은 장르. 없으면 `없음`.
    public let topGenreName: String
    /// 기록 수가 많은 순 → 최근에 들은 순 → 이름 순. 비어 있지 않다.
    public let artists: [ArtistStat]

    public init(totalCount: Int, artistCount: Int, topGenreName: String, artists: [ArtistStat]) {
        self.totalCount = totalCount
        self.artistCount = artistCount
        self.topGenreName = topGenreName
        self.artists = artists
    }
}
