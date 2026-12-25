import SharedSearchDomain

/// iTunes Search API로 구현한 `MusicCatalog`(ADR-0018, ARC-010). 키 없이 클라이언트가 직접 부른다.
@MainActor
public final class ITunesMusicCatalog: MusicCatalog, ArtistAlbumCatalog, GenreReleaseCatalog {
    public nonisolated static let provider = "itunes"

    private static let searchLimit = 20
    private static let genreSearchLimit = 50
    private static let albumTrackLimit = 200
    private static let artistAlbumLimit = 200
    private static let fallbackRegion = "us"

    private let remote: any ITunesRemoteDataSource
    private let deviceRegion: String

    /// - Parameter deviceRegion: 기기 지역의 ISO 국가 코드(`KR`, `jp`). 대소문자는 가리지 않는다.
    public init(remote: any ITunesRemoteDataSource, deviceRegion: String) {
        self.remote = remote
        self.deviceRegion = deviceRegion.lowercased()
    }

    public func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await searchTracks(matching: query, limit: Self.searchLimit)
    }

    public func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await searchAlbums(matching: query, limit: Self.searchLimit)
    }

    /// iTunes의 장르 값은 큰 분류뿐이라 세부장르로 거를 수 없다. 장르 이름을 검색어로 쓴다.
    public func albums(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await searchAlbums(matching: genreName, limit: Self.genreSearchLimit)
    }

    public func tracks(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await searchTracks(matching: genreName, limit: Self.genreSearchLimit)
    }

    private func searchTracks(matching term: String, limit: Int) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await items(\.track) { [remote] country throws(ITunesRemoteError) in
            try await remote.search(term: term, entity: .song, limit: limit, country: country)
        }
    }

    private func searchAlbums(matching term: String, limit: Int) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await items(\.album) { [remote] country throws(ITunesRemoteError) in
            try await remote.search(term: term, entity: .album, limit: limit, country: country)
        }
    }

    public func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await items(\.track) { [remote] country throws(ITunesRemoteError) in
            try await remote.lookup(id: album.id.value, entity: .song, limit: Self.albumTrackLimit, country: country)
        }
    }

    /// iTunes는 이 아티스트가 피처링한 다른 아티스트의 발매도 섞어 준다. 발매를 낸 아티스트가 같은 것만 남긴다.
    public func albums(byArtist artistID: CatalogID) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await items({ $0.album.flatMap { $0.artistID == artistID ? $0 : nil } }) { [remote] country throws(ITunesRemoteError) in
            try await remote.lookup(id: artistID.value, entity: .album, limit: Self.artistAlbumLimit, country: country)
        }
    }

    /// 기기 지역으로 먼저 묻고, 미지원 지역이거나 0건이면 US로 한 번만 다시 묻는다(ARC-010).
    /// 아티스트 조회는 앨범이 없어도 아티스트 행과 다른 아티스트의 발매를 주므로, 결과 행이 아니라 `item`으로 바꾼 개수로 0건을 판단한다.
    private func items<Item>(
        _ item: (ITunesResult) -> Item?,
        _ fetch: (_ country: String) async throws(ITunesRemoteError) -> ITunesBody
    ) async throws(MusicCatalogError) -> [Item] {
        do {
            let first = try await fetch(deviceRegion).results.compactMap(item)
            guard first.isEmpty, deviceRegion != Self.fallbackRegion else { return first }
        } catch .unsupportedRegion where deviceRegion != Self.fallbackRegion {
            // 아래에서 US로 다시 묻는다.
        } catch {
            throw Self.catalogError(error)
        }
        do {
            return try await fetch(Self.fallbackRegion).results.compactMap(item)
        } catch {
            throw Self.catalogError(error)
        }
    }

    private static func catalogError(_ error: ITunesRemoteError) -> MusicCatalogError {
        switch error {
        case .cancelled: .cancelled
        case .malformedResponse: .malformedResponse
        case .rateLimited: .rateLimited
        case .unreachable, .unsupportedRegion, .badStatus: .unavailable
        }
    }
}
