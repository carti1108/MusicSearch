@MainActor
public final class FetchAlbumTracksUseCaseImpl: FetchAlbumTracksUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    public func execute(album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        try await catalog.tracks(in: album)
    }
}
