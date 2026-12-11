@MainActor
public final class FindPreviewURLUseCaseImpl: FindPreviewURLUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    /// 다른 곡의 미리듣기를 틀지 않도록 제목·아티스트가 같은 곡만 쓴다(대소문자 무시).
    public func execute(title: String, artist: String) async -> String? {
        guard let tracks = try? await catalog.searchTracks(matching: "\(title) \(artist)") else { return nil }
        let match = tracks.first {
            Self.key($0.title) == Self.key(title) && Self.key($0.artist) == Self.key(artist)
        }
        return match?.previewURL
    }

    private static func key(_ text: String) -> String {
        text.lowercased().filter { !$0.isWhitespace }
    }
}
