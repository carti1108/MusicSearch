@MainActor
public final class FindPreviewURLUseCaseImpl: FindPreviewURLUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    /// 다른 곡의 미리듣기를 틀지 않도록 제목·아티스트가 같은 곡만 쓴다(대소문자 무시, COM-009-H).
    /// 아티스트는 쉼표 앞 첫 이름만 비교한다.
    public func execute(title: String, artist: String) async -> String? {
        let query = "\(title) \(CatalogName.mainArtist(artist))"
        guard let tracks = try? await catalog.searchTracks(matching: query) else { return nil }
        let match = tracks.first {
            CatalogName.isSameTitle($0.title, title) && CatalogName.isSameArtist($0.artist, artist)
        }
        return match?.previewURL
    }
}
