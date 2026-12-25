import SharedSearchDomain

/// 정해 둔 결과를 돌려주고 받은 장르 이름을 기록하는 가짜 카탈로그.
@MainActor
public final class FakeGenreReleaseCatalog: GenreReleaseCatalog {
    public var albumsResult: Result<[CatalogAlbum], MusicCatalogError>
    public var tracksResult: Result<[CatalogTrack], MusicCatalogError>
    public private(set) var albumGenreNames: [String] = []
    public private(set) var trackGenreNames: [String] = []

    public init(
        albums: Result<[CatalogAlbum], MusicCatalogError> = .success([]),
        tracks: Result<[CatalogTrack], MusicCatalogError> = .success([])
    ) {
        albumsResult = albums
        tracksResult = tracks
    }

    public func albums(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        albumGenreNames.append(genreName)
        return try albumsResult.get()
    }

    public func tracks(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        trackGenreNames.append(genreName)
        return try tracksResult.get()
    }
}
