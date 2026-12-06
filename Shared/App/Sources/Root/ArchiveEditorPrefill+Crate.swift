import SharedCrateDomain
import SharedFeatureArchiveEditorInterface

/// 크레이트에서 고른 작품으로 기록 시트를 미리 채운다(MAP-002).
extension ArchiveEditorPrefill {
    init(track: CrateTrack, genre: CrateGenre) {
        self.init(
            kind: .track, title: track.title, artist: track.artist,
            albumTitle: track.albumTitle, artworkURL: track.imageURL, genreID: genre.id
        )
    }

    init(album: CrateAlbum, genre: CrateGenre) {
        self.init(
            kind: .album, title: album.title, artist: album.artist,
            albumTitle: album.title, artworkURL: album.imageURL, genreID: genre.id
        )
    }
}
