@MainActor
public final class FetchArtistAlbumsUseCaseImpl: FetchArtistAlbumsUseCase {
    private let catalog: any ArtistAlbumCatalog

    public init(catalog: any ArtistAlbumCatalog) {
        self.catalog = catalog
    }

    public func execute(artistID: CatalogID, excluding releaseID: CatalogID) async throws(MusicCatalogError) -> [CatalogAlbum] {
        try await catalog.albums(byArtist: artistID).filter { $0.id != releaseID }
    }
}
