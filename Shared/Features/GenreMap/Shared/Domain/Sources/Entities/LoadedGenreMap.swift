public struct LoadedGenreMap: Equatable, Sendable {
    public enum Source: Equatable, Sendable {
        case server
        case cache
        case bundled
    }

    public let nodes: [GenreMapNode]
    public let source: Source

    public init(nodes: [GenreMapNode], source: Source) {
        self.nodes = nodes
        self.source = source
    }
}
