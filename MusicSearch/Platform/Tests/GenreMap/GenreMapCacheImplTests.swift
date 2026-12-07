import Foundation
import IOSPlatform
import SharedGenreMapDomain
import Testing

private let node = GenreMapNode(
    id: "shoegaze", displayName: "Shoegaze", categoryId: "rock", x: 0.25, y: -0.5,
    parentIds: ["alt-rock"], neighborIds: ["dream-pop", "noise-pop"]
)

/// 마지막으로 받은 장르 맵 파일 캐시(MAP-001 오프라인·초기 캐시).
@MainActor
final class GenreMapCacheImplTests {
    private let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    @Test func 저장한적이없을때_읽으면_nil인지() async {
        // given
        let cache = GenreMapCacheImpl(directory: directory)

        // when
        let nodes = await cache.cachedNodes()

        // then
        #expect(nodes == nil)
    }

    @Test func 저장했을때_새인스턴스로읽으면_같은노드를돌려주는지() async {
        // given
        await GenreMapCacheImpl(directory: directory).store([node])

        // when
        let nodes = await GenreMapCacheImpl(directory: directory).cachedNodes()

        // then
        #expect(nodes == [node])
    }

    @Test func 파일이깨졌을때_읽으면_nil인지() async throws {
        // given
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: directory.appendingPathComponent(GenreMapCacheImpl.fileName))

        // when
        let nodes = await GenreMapCacheImpl(directory: directory).cachedNodes()

        // then
        #expect(nodes == nil)
    }
}
