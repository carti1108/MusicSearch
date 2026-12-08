import SharedArchiveDomain
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

extension GenreMapSheet {
    /// 판정 결과에서 그 세부장르의 시트를 만든다(MAP-001). 지도에 없는 장르면 nil.
    static func make(genreID: String, snapshot: GenreMapSnapshot) -> GenreMapSheet? {
        let genres = snapshot.tiers.genres
        guard let target = genres.first(where: { $0.node.id == genreID }) else { return nil }
        let node = target.node
        switch target.tier {
        case .mine(let itemCount):
            let items = snapshot.items(inGenre: genreID)
            return .mine(MineGenreSheet(
                genreID: genreID,
                displayName: node.displayName,
                itemCount: itemCount,
                representative: items.representative(inGenre: genreID),
                recentMemo: items.lazy.compactMap(\.memo).first { !$0.isEmpty }
            ))
        case .adjacentUnexplored(let connectedMineIDs):
            return .unexplored(unexplored(node, isAdjacent: true, connectedMineIDs: connectedMineIDs, genres: genres))
        case .distant:
            return .unexplored(unexplored(node, isAdjacent: false, connectedMineIDs: [], genres: genres))
        }
    }

    /// 공유 계보는 이 장르의 계보 중 내 영역 세부장르도 가진 계보다.
    private static func unexplored(
        _ node: GenreMapNode,
        isAdjacent: Bool,
        connectedMineIDs: [String],
        genres: [ClassifiedGenre]
    ) -> UnexploredGenreSheet {
        let names = Dictionary(genres.map { ($0.node.id, $0.node.displayName) }, uniquingKeysWith: { first, _ in first })
        let mineLineage = Set(genres.filter(\.isMine).flatMap(\.node.parentIds))
        return UnexploredGenreSheet(
            genreID: node.id,
            displayName: node.displayName,
            isAdjacent: isAdjacent,
            connectedGenreNames: connectedMineIDs.compactMap { names[$0] },
            sharedLineageNames: node.parentIds.filter(mineLineage.contains).compactMap { names[$0] }
        )
    }
}

private extension ClassifiedGenre {
    var isMine: Bool {
        if case .mine = tier { return true }
        return false
    }
}
