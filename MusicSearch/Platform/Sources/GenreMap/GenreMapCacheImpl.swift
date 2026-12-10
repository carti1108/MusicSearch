import Foundation
import OSLog
import SharedGenreMapDomain

/// 마지막으로 받은 장르 맵을 JSON 파일로 보관한다(MAP-001 오프라인·초기 캐시).
/// 파일이 없거나 깨졌으면 캐시가 없는 것으로 본다.
@MainActor
public final class GenreMapCacheImpl: GenreMapCache {
    public static let fileName = "genre-map.json"

    private let fileURL: URL
    private let logger = Logger(subsystem: "MusicSearch", category: "GenreMapCache")

    /// 기본 위치는 앱 Caches 폴더다.
    public init(directory: URL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]) {
        fileURL = directory.appendingPathComponent(Self.fileName)
    }

    public func cachedNodes() async -> [GenreMapNode]? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        do {
            return try JSONDecoder().decode([StoredGenreMapNode].self, from: data).map(\.node)
        } catch {
            logger.error("장르 맵 캐시를 읽지 못함: \(error.localizedDescription)")
            return nil
        }
    }

    public func store(_ nodes: [GenreMapNode]) async {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(nodes.map(StoredGenreMapNode.init)).write(to: fileURL, options: .atomic)
        } catch {
            logger.error("장르 맵 캐시를 쓰지 못함: \(error.localizedDescription)")
        }
    }
}
