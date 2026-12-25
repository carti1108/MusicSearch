import Foundation
import SharedGenreMapDomain

/// 앱에 넣은 장르 맵 파일(`MusicSearch/Platform/Resources/genre-map.json`)을 그대로 읽어 가짜 저장소에 넣는다.
/// 파일만 같이 쓰고 `IOSPlatform` 구현은 쓰지 않는다.
enum GenreMapExampleData {
    static let nodes: [GenreMapNode] = {
        guard let url = Bundle.main.url(forResource: "genre-map", withExtension: "json"),
              let body = try? JSONDecoder().decode(Body.self, from: Data(contentsOf: url))
        else { preconditionFailure("Example에 넣은 genre-map.json을 읽지 못함") }
        return body.genres.map(\.node)
    }()

    private struct Body: Decodable {
        let genres: [Genre]
    }

    private struct Genre: Decodable {
        let id: String
        let displayName: String
        let categoryId: String
        let x: Double
        let y: Double
        let parentIds: [String]
        let neighborIds: [String]

        var node: GenreMapNode {
            GenreMapNode(
                id: id, displayName: displayName, categoryId: categoryId, x: x, y: y, parentIds: parentIds, neighborIds: neighborIds
            )
        }
    }
}
