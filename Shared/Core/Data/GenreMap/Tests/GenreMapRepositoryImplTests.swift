import SharedCommonDomain
@testable import SharedGenreMapData
import SharedGenreMapDomain
import Testing

@MainActor
private final class StubGenreMapRemoteDataSource: GenreMapRemoteDataSource {
    let body: GenreMapBody

    init(body: GenreMapBody) {
        self.body = body
    }

    func genreMap() async throws(BackendError) -> GenreMapBody { body }
}

@MainActor
struct GenreMapRepositoryImplTests {
    @Test func 원격이장르맵을돌려줄때_장르맵을요청하면_노드로바꾸는지() async throws {
        // given
        let remote = StubGenreMapRemoteDataSource(body: GenreMapBody(genres: [.init(
            id: "dream-pop", displayName: "Dream Pop", categoryId: "rock", x: -0.25, y: 0.5,
            parentIds: ["alternative-rock"], neighborIds: ["shoegaze"]
        )]))

        // when
        let nodes = try await GenreMapRepositoryImpl(remote: remote).genreMap()

        // then
        #expect(nodes == [GenreMapNode(
            id: "dream-pop", displayName: "Dream Pop", categoryId: "rock", x: -0.25, y: 0.5,
            parentIds: ["alternative-rock"], neighborIds: ["shoegaze"]
        )])
    }
}
