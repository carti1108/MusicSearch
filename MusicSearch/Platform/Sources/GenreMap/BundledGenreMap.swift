import Foundation
import OSLog
import SharedGenreMapDomain

/// 앱에 넣은 장르 맵(MAP-001 내장 정적 번들). 서버도 마지막 캐시도 없을 때 지도를 그린다.
/// `Resources/genre-map.json`은 `GET /api/v1/genres/map` 응답을 그대로 저장한 것이다.
public enum BundledGenreMap {
    public static let resourceName = "genre-map"
    private static let logger = Logger(subsystem: "MusicSearch", category: "BundledGenreMap")

    public static func nodes() -> [GenreMapNode] {
        let url = Bundle.module.url(forResource: resourceName, withExtension: "json")
        return nodes(from: url.flatMap { try? Data(contentsOf: $0) })
    }

    /// 파일이 없거나 깨졌으면 빈 목록이다. 그때는 서버나 캐시가 없으면 지도를 그리지 못한다.
    public static func nodes(from data: Data?) -> [GenreMapNode] {
        guard let data else {
            logger.error("내장 장르 맵 파일이 없음")
            return []
        }
        do {
            return try JSONDecoder().decode(Body.self, from: data).genres.map(\.node)
        } catch {
            logger.error("내장 장르 맵을 읽지 못함: \(error.localizedDescription)")
            return []
        }
    }

    private struct Body: Decodable {
        let genres: [StoredGenreMapNode]
    }
}
