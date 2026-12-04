import SharedGenreMapDomain

struct GenreMapBody: Decodable {
    struct Node: Decodable {
        let id: String
        let displayName: String
        let categoryId: String
        let x: Double
        let y: Double
        let parentIds: [String]
        let neighborIds: [String]

        var domain: GenreMapNode {
            GenreMapNode(
                id: id, displayName: displayName, categoryId: categoryId, x: x, y: y,
                parentIds: parentIds, neighborIds: neighborIds
            )
        }
    }

    let genres: [Node]
}
