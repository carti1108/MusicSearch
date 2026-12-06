import SharedSearchDomain

/// iTunes Search API로 구현한 `MusicCatalog`(ADR-0018, ARC-010). 키 없이 클라이언트가 직접 부른다.
@MainActor
public final class ITunesMusicCatalog: MusicCatalog {
    public nonisolated static let provider = "itunes"

    private static let searchLimit = 20
    private static let albumTrackLimit = 200
    private static let fallbackRegion = "us"

    private let remote: any ITunesRemoteDataSource
    private let deviceRegion: String

    /// - Parameter deviceRegion: 기기 지역의 ISO 국가 코드(`KR`, `jp`). 대소문자는 가리지 않는다.
    public init(remote: any ITunesRemoteDataSource, deviceRegion: String) {
        self.remote = remote
        self.deviceRegion = deviceRegion.lowercased()
    }

    public func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await results { [remote] country throws(ITunesRemoteError) in
            try await remote.search(term: query, entity: .song, limit: Self.searchLimit, country: country)
        }.compactMap(\.track)
    }

    public func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await results { [remote] country throws(ITunesRemoteError) in
            try await remote.search(term: query, entity: .album, limit: Self.searchLimit, country: country)
        }.compactMap(\.album)
    }

    public func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await results { [remote] country throws(ITunesRemoteError) in
            try await remote.lookup(id: album.id.value, entity: .song, limit: Self.albumTrackLimit, country: country)
        }.compactMap(\.track)
    }

    /// 기기 지역으로 먼저 묻고, 미지원 지역이거나 0건이면 US로 한 번만 다시 묻는다(ARC-010).
    private func results(
        _ fetch: (_ country: String) async throws(ITunesRemoteError) -> ITunesBody
    ) async throws(MusicCatalogError) -> [ITunesResult] {
        do {
            let first = try await fetch(deviceRegion).results
            guard first.isEmpty, deviceRegion != Self.fallbackRegion else { return first }
        } catch .unsupportedRegion where deviceRegion != Self.fallbackRegion {
            // 아래에서 US로 다시 묻는다.
        } catch {
            throw Self.catalogError(error)
        }
        do {
            return try await fetch(Self.fallbackRegion).results
        } catch {
            throw Self.catalogError(error)
        }
    }

    private static func catalogError(_ error: ITunesRemoteError) -> MusicCatalogError {
        switch error {
        case .cancelled: .cancelled
        case .malformedResponse: .malformedResponse
        case .unreachable, .unsupportedRegion, .badStatus: .unavailable
        }
    }
}
