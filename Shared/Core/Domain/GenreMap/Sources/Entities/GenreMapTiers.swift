/// 장르 맵 3단계 위계 판정 결과(MAP-001). 지도는 모든 세부장르를 그린다.
public struct GenreMapTiers: Equatable, Sendable {
    /// 지도 노드 순서를 유지한다.
    public let genres: [ClassifiedGenre]
    /// 아카이브가 비어 안내 문구를 띄워야 하는지.
    public let isArchiveEmpty: Bool

    public init(genres: [ClassifiedGenre], isArchiveEmpty: Bool) {
        self.genres = genres
        self.isArchiveEmpty = isArchiveEmpty
    }

    public func tier(of genreID: String) -> GenreTier? {
        genres.first { $0.node.id == genreID }?.tier
    }
}
