import SharedGenreMapDomain

/// 파일에 쓰는 장르 맵 노드 모양. `GET /api/v1/genres/map` 노드와 같다.
/// 도메인 엔티티는 Foundation을 모르므로 캐시·내장 파일이 여기서 변환한다.
struct StoredGenreMapNode: Codable {
    let id: String
    let displayName: String
    let categoryId: String
    let x: Double
    let y: Double
    let parentIds: [String]
    let neighborIds: [String]

    init(_ node: GenreMapNode) {
        id = node.id
        displayName = node.displayName
        categoryId = node.categoryId
        x = node.x
        y = node.y
        parentIds = node.parentIds
        neighborIds = node.neighborIds
    }

    var node: GenreMapNode {
        GenreMapNode(
            id: id, displayName: displayName, categoryId: categoryId, x: x, y: y,
            parentIds: parentIds, neighborIds: neighborIds
        )
    }
}
