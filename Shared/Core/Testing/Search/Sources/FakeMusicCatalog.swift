import SharedSearchDomain

/// 정해 둔 결과를 돌려주고 받은 검색어를 기록하는 가짜 카탈로그.
@MainActor
public final class FakeMusicCatalog: MusicCatalog {
    public var tracksResult: Result<[CatalogTrack], MusicCatalogError>
    public var albumsResult: Result<[CatalogAlbum], MusicCatalogError>
    public var albumTracksResult: Result<[CatalogTrack], MusicCatalogError>
    public private(set) var queries: [String] = []

    public init(
        tracks: Result<[CatalogTrack], MusicCatalogError> = .success([]),
        albums: Result<[CatalogAlbum], MusicCatalogError> = .success([]),
        albumTracks: Result<[CatalogTrack], MusicCatalogError> = .success([])
    ) {
        tracksResult = tracks
        albumsResult = albums
        albumTracksResult = albumTracks
    }

    public func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        queries.append(query)
        return try tracksResult.get()
    }

    public func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        queries.append(query)
        return try albumsResult.get()
    }

    public func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        try albumTracksResult.get()
    }
}
