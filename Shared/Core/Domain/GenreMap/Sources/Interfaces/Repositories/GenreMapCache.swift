/// 마지막으로 받은 장르 맵을 보관한다. 플랫폼이 구현한다.
@MainActor
public protocol GenreMapCache: AnyObject {
    func cachedNodes() async -> [GenreMapNode]?
    func store(_ nodes: [GenreMapNode]) async
}
