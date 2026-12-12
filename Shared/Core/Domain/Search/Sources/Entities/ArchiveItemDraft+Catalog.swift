import SharedArchiveDomain
import SharedSearchDomain

/// 검색에서 고른 곡·앨범으로 기록 값을 채운다. 사용자가 이미 고른 장르·평점·메모는 그대로 둔다.
extension ArchiveItemDraft {
    mutating func fill(from track: CatalogTrack) {
        kind = .track
        title = track.title
        artist = track.artist
        albumTitle = track.albumTitle
        artworkURL = track.artworkURL
        releaseDate = track.releaseDate
        platformIDs = [track.id.provider: track.id.value]
        highlightTrackTitles = []
    }

    mutating func fill(from album: CatalogAlbum) {
        kind = .album
        title = album.title
        artist = album.artist
        albumTitle = album.title
        artworkURL = album.artworkURL
        releaseDate = album.releaseDate
        platformIDs = [album.id.provider: album.id.value]
        highlightTrackTitles = []
    }
}
