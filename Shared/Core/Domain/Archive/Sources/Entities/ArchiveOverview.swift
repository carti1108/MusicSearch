/// 아카이브 메인 목록과 대시보드 값(ARC-008).
public struct ArchiveOverview: Equatable, Sendable {
    /// 청취일 최신순.
    public let items: [ArchiveItem]
    /// 가장 많이 기록한 장르. 건수가 같으면 ID 이름순으로 앞선 장르, 항목이 없으면 nil.
    public let topGenreID: String?
    /// 기록된 장르 ID, 이름순(필터 칩 목록).
    public let genreIDs: [String]

    public var totalCount: Int { items.count }

    public init(items: [ArchiveItem]) {
        let sorted = items.enumerated()
            .sorted { lhs, rhs in
                lhs.element.listenDate == rhs.element.listenDate
                    ? lhs.offset < rhs.offset
                    : lhs.element.listenDate > rhs.element.listenDate
            }
            .map(\.element)
        let counts = sorted.reduce(into: [String: Int]()) { counts, item in
            for genreID in item.genreIDs { counts[genreID, default: 0] += 1 }
        }
        self.items = sorted
        self.genreIDs = counts.keys.sorted()
        self.topGenreID = counts.min { lhs, rhs in
            lhs.value == rhs.value ? lhs.key < rhs.key : lhs.value > rhs.value
        }?.key
    }

    /// 항목 하나를 뺀 새 개요. 대시보드 값도 다시 센다.
    public func removing(id: ArchiveItemID) -> ArchiveOverview {
        ArchiveOverview(items: items.filter { $0.id != id })
    }
}
