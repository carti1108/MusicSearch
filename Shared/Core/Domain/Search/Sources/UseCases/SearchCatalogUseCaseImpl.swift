@MainActor
public final class SearchCatalogUseCaseImpl: SearchCatalogUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    public func execute(query: String) async throws(MusicCatalogError) -> CatalogSearchResult {
        let trimmed = Self.trimmed(query)
        guard !trimmed.isEmpty else { return CatalogSearchResult() }
        let tracks = try await catalog.searchTracks(matching: trimmed)
        let albums = try await catalog.searchAlbums(matching: trimmed)
        return CatalogSearchResult(tracks: tracks, albums: albums)
    }

    private static func trimmed(_ text: String) -> String {
        String(text.drop(while: \.isWhitespace).reversed().drop(while: \.isWhitespace).reversed())
    }
}
