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

    /// 지도를 처음 열 때 맞출 세부장르(MAP-001). 기록이 가장 많은 내 영역 세부장르,
    /// 같으면 가장 최근에 들은 쪽, 그래도 같으면 지도 순서가 앞선 쪽. 내 영역이 없으면 nil.
    public var focusGenreID: String? {
        let candidates = tiers.genres.compactMap { genre -> (id: String, count: Int, latest: Double)? in
            guard case .mine(let count) = genre.tier else { return nil }
            let latest = items(inGenre: genre.node.id).first?.listenDate.secondsSince1970 ?? -.infinity
            return (genre.node.id, count, latest)
        }
        // max(by:)는 같으면 뒤의 것을 돌려주므로, 지도 순서가 앞선 쪽을 남기려고 뒤집어서 찾는다.
        return candidates.reversed().max { lhs, rhs in
            (lhs.count, lhs.latest) < (rhs.count, rhs.latest)
        }?.id
    }
}
