import SharedSearchDomain

/// 정해 둔 앨범을 돌려주고 받은 아티스트 ID를 기록하는 가짜 카탈로그.
@MainActor
public final class FakeArtistAlbumCatalog: ArtistAlbumCatalog {
    public var result: Result<[CatalogAlbum], MusicCatalogError>
    public private(set) var artistIDs: [CatalogID] = []

    public init(result: Result<[CatalogAlbum], MusicCatalogError> = .success([])) {
        self.result = result
    }

    public func albums(byArtist artistID: CatalogID) async throws(MusicCatalogError) -> [CatalogAlbum] {
        artistIDs.append(artistID)
        return try result.get()
    }
}
