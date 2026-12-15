import SharedBackendInfrastructure
import SharedCommonDomain
import SharedNetworkInfrastructure
import SharedSearchData

/// 백엔드 곡·앨범 검색 API 호출(ARC-010, ADR-0025).
@MainActor
public final class SearchRemoteDataSourceImpl: SearchRemoteDataSource {
    private let client: BackendClient

    public init(client: BackendClient) {
        self.client = client
    }

    public func searchTracks(query: String, market: String) async throws(BackendError) -> TrackSearchBody {
        try await get("/api/v1/search/tracks?q=\(percentEncoded(query))&market=\(percentEncoded(market))")
    }

    public func searchAlbums(query: String, market: String) async throws(BackendError) -> AlbumSearchBody {
        try await get("/api/v1/search/albums?q=\(percentEncoded(query))&market=\(percentEncoded(market))")
    }

    public func albumTracks(albumID: String, market: String) async throws(BackendError) -> AlbumTracksBody {
        try await get("/api/v1/search/albums/\(percentEncoded(albumID))/tracks?market=\(percentEncoded(market))")
    }

    private func get<Body: Decodable>(_ path: String) async throws(BackendError) -> Body {
        try await client.send(HTTPRequest(method: .get, path: path), as: Body.self)
    }
}
