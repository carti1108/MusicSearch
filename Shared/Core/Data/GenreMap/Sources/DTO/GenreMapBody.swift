import SharedGenreMapDomain

public struct GenreMapBody: Decodable, Sendable {
    public struct Node: Decodable, Sendable {
        public let id: String
        public let displayName: String
        public let categoryId: String
        public let x: Double
        public let y: Double
        public let parentIds: [String]
        public let neighborIds: [String]

        var domain: GenreMapNode {
            GenreMapNode(
                id: id, displayName: displayName, categoryId: categoryId, x: x, y: y,
                parentIds: parentIds, neighborIds: neighborIds
            )
        }
    }

    public let genres: [Node]
}
