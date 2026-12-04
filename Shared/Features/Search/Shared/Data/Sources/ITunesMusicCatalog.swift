import SharedInfrastructure
import SharedSearchDomain

/// iTunes Search API로 구현한 `MusicCatalog`(ADR-0018, ARC-010). 키 없이 클라이언트가 직접 부른다.
/// 전송 구현은 `https://itunes.apple.com`을 서버 주소로 붙인다.
@MainActor
public final class ITunesMusicCatalog: MusicCatalog {
    public nonisolated static let provider = "itunes"

    private static let searchLimit = 20
    private static let albumTrackLimit = 200
    private static let fallbackRegion = "us"
    private static let unsupportedRegionStatus = 400

    private let transport: any HTTPTransport
    private let deviceRegion: String

    /// - Parameter deviceRegion: 기기 지역의 ISO 국가 코드(`KR`, `jp`). 대소문자는 가리지 않는다.
    public init(transport: any HTTPTransport, deviceRegion: String) {
        self.transport = transport
        self.deviceRegion = deviceRegion.lowercased()
    }

    public func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await results { "/search?term=\(percentEncoded(query))&entity=song&limit=\(Self.searchLimit)&country=\($0)" }
            .compactMap(\.track)
    }

    public func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await results { "/search?term=\(percentEncoded(query))&entity=album&limit=\(Self.searchLimit)&country=\($0)" }
            .compactMap(\.album)
    }

    public func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await results { "/lookup?id=\(percentEncoded(album.id.value))&entity=song&limit=\(Self.albumTrackLimit)&country=\($0)" }
            .compactMap(\.track)
    }

    /// 기기 지역으로 먼저 묻고, 400(미지원 지역)이거나 0건이면 US로 한 번만 다시 묻는다(ARC-010).
    private func results(path: (_ country: String) -> String) async throws(MusicCatalogError) -> [ITunesResult] {
        let first = try await fetch(path(deviceRegion))
        guard deviceRegion != Self.fallbackRegion else { return try first.get() }
        if case .success(let results) = first, !results.isEmpty { return results }
        return try await fetch(path(Self.fallbackRegion)).get()
    }

    /// 미지원 지역(400)은 재검색 여부를 정하도록 실패 값으로 돌려준다. 그 밖의 실패는 바로 던진다.
    private func fetch(_ path: String) async throws(MusicCatalogError) -> Result<[ITunesResult], MusicCatalogError> {
        let response: HTTPResponse
        do {
            response = try await transport.send(HTTPRequest(method: .get, path: path))
        } catch {
            switch error {
            case .cancelled: throw MusicCatalogError.cancelled
            case .unreachable: throw MusicCatalogError.unavailable
            }
        }
        if response.status == Self.unsupportedRegionStatus { return .failure(.unavailable) }
        guard (200..<300).contains(response.status) else { throw MusicCatalogError.unavailable }
        guard let body = JSONCoding.decode(ITunesBody.self, from: response.body) else {
            throw MusicCatalogError.malformedResponse
        }
        return .success(body.results)
    }
}
