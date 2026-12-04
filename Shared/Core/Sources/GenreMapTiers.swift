/// 2D 장르 맵의 세부장르 하나. `GET /api/v1/genres/map` 노드와 같은 모양(MAP-001, REC-001-B).
public struct GenreMapNode: Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let categoryId: String
    /// 정규화 좌표(-1~1).
    public let x: Double
    public let y: Double
    /// 지도에 오른 계보만.
    public let parentIds: [String]
    /// 유사도 상위 인접 세부장르, 유사도 순. 대칭이 아니다.
    public let neighborIds: [String]

    public init(
        id: String,
        displayName: String,
        categoryId: String,
        x: Double,
        y: Double,
        parentIds: [String],
        neighborIds: [String]
    ) {
        self.id = id
        self.displayName = displayName
        self.categoryId = categoryId
        self.x = x
        self.y = y
        self.parentIds = parentIds
        self.neighborIds = neighborIds
    }
}

/// 세부장르의 3단계 위계(MAP-001).
public enum GenreTier: Equatable, Sendable {
    /// 아카이브 1건 이상. 강조 정도에 쓰는 건수와 기준점 수.
    case mine(itemCount: Int, anchorCount: Int)
    /// 아카이브 0건이고 내 영역 세부장르의 `neighborIds`·`parentIds`에 든 장르. 연결된 내 장르(지도 순서).
    /// 아카이브가 비었으면 모든 장르가 빈 목록으로 여기에 든다.
    case adjacentUnexplored(connectedMineIDs: [String])
    case distant
}

/// 지도 보기 범위(MAP-001).
public enum MapScope: Hashable, Sendable {
    /// 모든 세부장르.
    case all
    /// 내 영역과 인접 미개척만.
    case nearby
}

public struct ClassifiedGenre: Equatable, Sendable {
    public let node: GenreMapNode
    public let tier: GenreTier
}

public struct GenreMapTiers: Equatable, Sendable {
    /// 지도 노드 순서를 유지한다.
    public let genres: [ClassifiedGenre]
    /// 아카이브가 비어 안내 문구를 띄워야 하는지.
    public let isArchiveEmpty: Bool

    public static func classify(nodes: [GenreMapNode], items: [ArchiveItem]) -> GenreMapTiers {
        guard !items.isEmpty else {
            return GenreMapTiers(
                genres: nodes.map { ClassifiedGenre(node: $0, tier: .adjacentUnexplored(connectedMineIDs: [])) },
                isArchiveEmpty: true
            )
        }
        let counts = genreCounts(items)
        let mineNodes = nodes.filter { counts[$0.id] != nil }
        let genres = nodes.map { node in
            ClassifiedGenre(node: node, tier: tier(of: node, counts: counts, mineNodes: mineNodes))
        }
        return GenreMapTiers(genres: genres, isArchiveEmpty: false)
    }

    public func tier(of genreID: String) -> GenreTier? {
        genres.first { $0.node.id == genreID }?.tier
    }

    public func visibleGenres(in scope: MapScope) -> [ClassifiedGenre] {
        switch scope {
        case .all:
            genres
        case .nearby:
            genres.filter { $0.tier != .distant }
        }
    }

    private static func tier(of node: GenreMapNode, counts: [String: (items: Int, anchors: Int)], mineNodes: [GenreMapNode]) -> GenreTier {
        if let count = counts[node.id] {
            return .mine(itemCount: count.items, anchorCount: count.anchors)
        }
        let connected = mineNodes
            .filter { $0.neighborIds.contains(node.id) || $0.parentIds.contains(node.id) }
            .map(\.id)
        return connected.isEmpty ? .distant : .adjacentUnexplored(connectedMineIDs: connected)
    }

    /// 세부장르별 항목 수와 기준점 수. 한 항목의 같은 장르 중복은 한 번만 센다.
    private static func genreCounts(_ items: [ArchiveItem]) -> [String: (items: Int, anchors: Int)] {
        var counts: [String: (items: Int, anchors: Int)] = [:]
        for item in items {
            for genreID in Set(item.genreIDs) {
                let current = counts[genreID] ?? (items: 0, anchors: 0)
                counts[genreID] = (items: current.items + 1, anchors: current.anchors + (item.isAnchor ? 1 : 0))
            }
        }
        return counts
    }
}
