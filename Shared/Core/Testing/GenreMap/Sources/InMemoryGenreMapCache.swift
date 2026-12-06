import SharedGenreMapDomain

@MainActor
public final class InMemoryGenreMapCache: GenreMapCache {
    private var nodes: [GenreMapNode]?

    public init(nodes: [GenreMapNode]? = nil) {
        self.nodes = nodes
    }

    public func cachedNodes() async -> [GenreMapNode]? { nodes }

    public func store(_ nodes: [GenreMapNode]) async { self.nodes = nodes }
}
