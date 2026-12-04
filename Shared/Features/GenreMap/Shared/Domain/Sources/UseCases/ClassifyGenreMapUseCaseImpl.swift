import SharedArchiveDomain

public struct ClassifyGenreMapUseCaseImpl: ClassifyGenreMapUseCase {
    public init() {}

    public func execute(nodes: [GenreMapNode], items: [ArchiveItem]) -> GenreMapTiers {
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

    private func tier(of node: GenreMapNode, counts: [String: (items: Int, anchors: Int)], mineNodes: [GenreMapNode]) -> GenreTier {
        if let count = counts[node.id] {
            return .mine(itemCount: count.items, anchorCount: count.anchors)
        }
        let connected = mineNodes
            .filter { $0.neighborIds.contains(node.id) || $0.parentIds.contains(node.id) }
            .map(\.id)
        return connected.isEmpty ? .distant : .adjacentUnexplored(connectedMineIDs: connected)
    }

    /// 세부장르별 항목 수와 기준점 수. 한 항목의 같은 장르 중복은 한 번만 센다.
    private func genreCounts(_ items: [ArchiveItem]) -> [String: (items: Int, anchors: Int)] {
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
