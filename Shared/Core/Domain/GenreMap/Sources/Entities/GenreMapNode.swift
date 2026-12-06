/// 2D 장르 맵의 세부장르 하나. `GET /api/v1/genres/map` 노드와 같은 모양(MAP-001, REC-001-B).
public struct GenreMapNode: Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let categoryId: String
    /// 정규화 좌표(-1~1).
    public let x: Double
    public let y: Double
    /// 지도에 오른 계보만.
    public let parentIds: [String]
    /// 유사도 상위 인접 세부장르, 유사도 순. 대칭이 아니다.
    public let neighborIds: [String]

    public init(
        id: String,
        displayName: String,
        categoryId: String,
        x: Double,
        y: Double,
        parentIds: [String],
        neighborIds: [String]
    ) {
        self.id = id
        self.displayName = displayName
        self.categoryId = categoryId
        self.x = x
        self.y = y
        self.parentIds = parentIds
        self.neighborIds = neighborIds
    }
}
