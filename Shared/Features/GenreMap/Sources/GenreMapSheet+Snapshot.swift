import SharedArchiveDomain
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

extension GenreMapSheet {
    /// 판정 결과에서 그 세부장르의 시트를 만든다(MAP-001). 지도에 없는 장르면 nil.
    static func make(genreID: String, snapshot: GenreMapSnapshot) -> GenreMapSheet? {
        let genres = snapshot.tiers.genres
        guard let target = genres.first(where: { $0.node.id == genreID }) else { return nil }
        let node = target.node
        let names = Dictionary(genres.map { ($0.node.id, $0.node.displayName) }, uniquingKeysWith: { first, _ in first })
        switch target.tier {
        case .mine(let itemCount):
            return .mine(MineGenreSheet(
                genreID: genreID,
                displayName: node.displayName,
                itemCount: itemCount,
                items: snapshot.items(inGenre: genreID)
            ))
        case .adjacentUnexplored(let connectedMineIDs):
            return .unexplored(UnexploredGenreSheet(
                genreID: genreID,
                displayName: node.displayName,
                connectedGenreNames: connectedMineIDs.compactMap { names[$0] }
            ))
        case .distant:
            return .distant(DistantGenreSheet(
                genreID: genreID,
                displayName: node.displayName,
                nearbyGenreNames: node.neighborIds.compactMap { names[$0] }
            ))
        }
    }
}
