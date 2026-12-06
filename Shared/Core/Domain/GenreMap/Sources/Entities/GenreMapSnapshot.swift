import SharedArchiveDomain

/// 지도 화면 한 번 그리기에 쓰는 위계 판정 결과와 그 근거가 된 아카이브 항목(MAP-001).
public struct GenreMapSnapshot: Equatable, Sendable {
    public let tiers: GenreMapTiers
    public let items: [ArchiveItem]

    public init(tiers: GenreMapTiers, items: [ArchiveItem]) {
        self.tiers = tiers
        self.items = items
    }

    /// 그 세부장르가 붙은 항목, 청취일 최신순.
    public func items(inGenre genreID: String) -> [ArchiveItem] {
        items
            .filter { $0.genreIDs.contains(genreID) }
            .sorted { $0.listenDate > $1.listenDate }
    }
}
