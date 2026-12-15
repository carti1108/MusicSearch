@MainActor
public final class FindPreviewURLUseCaseImpl: FindPreviewURLUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    /// 다른 곡의 미리듣기를 틀지 않도록 제목·아티스트가 같은 곡만 쓴다(대소문자 무시, COM-009-H).
    /// 아티스트는 쉼표 앞 첫 이름만 비교한다. Spotify 기록은 `Daft Punk, Pharrell Williams`처럼 여러 명을 잇는다.
    public func execute(title: String, artist: String) async -> String? {
        let mainArtist = Self.firstArtist(artist)
        guard let tracks = try? await catalog.searchTracks(matching: "\(title) \(mainArtist)") else { return nil }
        let match = tracks.first {
            Self.key($0.title) == Self.key(title) && Self.key(Self.firstArtist($0.artist)) == Self.key(mainArtist)
        }
        return match?.previewURL
    }

    private static func firstArtist(_ artist: String) -> String {
        String(artist.split(separator: ",", maxSplits: 1).first ?? Substring(artist))
    }

    private static func key(_ text: String) -> String {
        text.lowercased().filter { !$0.isWhitespace }
    }
}
