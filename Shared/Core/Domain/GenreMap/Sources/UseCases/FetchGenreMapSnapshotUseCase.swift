/// 장르 맵과 아카이브 항목을 불러와 3단계 위계로 판정한다(MAP-001).
@MainActor
public protocol FetchGenreMapSnapshotUseCase: AnyObject {
    func execute() async throws -> GenreMapSnapshot
}
