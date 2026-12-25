@MainActor
public final class FindReleaseUseCaseImpl: FindReleaseUseCase {
    private let catalog: any MusicCatalog

    public init(catalog: any MusicCatalog) {
        self.catalog = catalog
    }

    /// 앨범 이름으로 먼저 찾고, 같은 발매가 없으면 제목으로 찾아 그 곡이 실린 발매를 본다.
    public func execute(title: String, artist: String, albumTitle: String?) async throws(MusicCatalogError) -> ReleaseMatch {
        let mainArtist = CatalogName.mainArtist(artist)
        let albumTitle = albumTitle.flatMap { $0.allSatisfy(\.isWhitespace) ? nil : $0 }

        if let albumTitle {
            let albums = try await catalog.searchAlbums(matching: "\(albumTitle) \(mainArtist)")
                .filter { CatalogName.isSameArtist($0.artist, artist) }
            if let match = Self.match(albums, albumTitle: albumTitle) { return match }
        }

        let releases = Self.releases(of: try await catalog.searchTracks(matching: "\(title) \(mainArtist)"))
            .filter { CatalogName.isSameArtist($0.artist, artist) }
        if let albumTitle, let match = Self.match(releases, albumTitle: albumTitle) { return match }
        return releases.isEmpty ? .notFound : .candidates(releases)
    }

    /// 앨범 이름이 같은 발매가 하나면 확정, 여러 개면 그 발매들만 후보, 없으면 nil.
    private static func match(_ releases: [CatalogAlbum], albumTitle: String) -> ReleaseMatch? {
        let same = releases.filter { CatalogName.isSameAlbum($0.title, albumTitle) }
        guard let first = same.first else { return nil }
        return same.count == 1 ? .confirmed(first) : .candidates(same)
    }

    /// 곡이 실린 발매. 같은 발매는 처음 것만 남긴다. 곡의 발매일은 발매의 발매일과 다를 수 있어 채우지 않는다.
    private static func releases(of tracks: [CatalogTrack]) -> [CatalogAlbum] {
        tracks.reduce(into: []) { releases, track in
            guard let id = track.albumID, let title = track.albumTitle, !releases.contains(where: { $0.id == id }) else { return }
            releases.append(CatalogAlbum(
                id: id, title: title, artist: track.artist, artistID: track.artistID,
                artworkURL: track.artworkURL, genreName: track.genreName
            ))
        }
    }
}
