extension CatalogAlbum {
    /// 곡이 실린 발매. 같은 발매는 처음 것만 남긴다. 곡의 발매일은 발매의 발매일과 다를 수 있어 채우지 않는다.
    static func releases(of tracks: [CatalogTrack]) -> [CatalogAlbum] {
        tracks.reduce(into: []) { releases, track in
            guard let id = track.albumID, let title = track.albumTitle, !releases.contains(where: { $0.id == id }) else { return }
            releases.append(CatalogAlbum(
                id: id, title: title, artist: track.artist, artistID: track.artistID,
                artworkURL: track.artworkURL, genreName: track.genreName
            ))
        }
    }
}
