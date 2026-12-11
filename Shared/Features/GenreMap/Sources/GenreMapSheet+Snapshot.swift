import SharedArchiveDomain
import SharedCrateDomain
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
            return .mine(MineGenreSheet(
                genreID: genreID,
                displayName: node.displayName,
                itemCount: itemCount,
                items: snapshot.items(inGenre: genreID)
            ))
        case .adjacentUnexplored(let connectedMineIDs):
            return .unexplored(unexplored(node, isAdjacent: true, connectedMineIDs: connectedMineIDs, genres: genres))
        case .distant:
            return .unexplored(unexplored(node, isAdjacent: false, connectedMineIDs: [], genres: genres))
        }
    }

    private static func unexplored(
        _ node: GenreMapNode,
        isAdjacent: Bool,
        connectedMineIDs: [String],
        genres: [ClassifiedGenre]
    ) -> UnexploredGenreSheet {
        let names = Dictionary(genres.map { ($0.node.id, $0.node.displayName) }, uniquingKeysWith: { first, _ in first })
        return UnexploredGenreSheet(
            genreID: node.id,
            displayName: node.displayName,
            isAdjacent: isAdjacent,
            connectedGenreNames: connectedMineIDs.compactMap { names[$0] }
        )
    }

    /// 들어보기·More로 열 크레이트의 세부장르.
    var crateGenre: CrateGenre {
        switch self {
        case .mine(let sheet): CrateGenre(id: sheet.genreID, displayName: sheet.displayName)
        case .unexplored(let sheet): CrateGenre(id: sheet.genreID, displayName: sheet.displayName)
        }
    }
}
