public struct ClassifiedGenre: Equatable, Sendable {
    public let node: GenreMapNode
    public let tier: GenreTier

    public init(node: GenreMapNode, tier: GenreTier) {
        self.node = node
        self.tier = tier
    }
}
