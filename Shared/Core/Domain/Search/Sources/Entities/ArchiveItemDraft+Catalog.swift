import SharedArchiveDomain

/// 검색에서 고른 곡·앨범으로 기록 값을 채운다(기록 화면, 검색 결과 하트 ARC-003-D). 사용자가 이미 고른 장르·평점·메모는 그대로 둔다.
extension ArchiveItemDraft {
    public mutating func fill(from track: CatalogTrack) {
        kind = .track
        title = track.title
        artist = track.artist
        albumTitle = track.albumTitle.map(ReleaseType.removingSuffix(from:))
        artworkURL = track.artworkURL
        releaseDate = track.releaseDate
        platformIDs = [track.id.provider: track.id.value]
        highlightTrackTitles = []
        releaseType = nil
    }

    public mutating func fill(from album: CatalogAlbum) {
        kind = .album
        let name = ReleaseType.removingSuffix(from: album.title)
        title = name
        artist = album.artist
        albumTitle = name
        artworkURL = album.artworkURL
        releaseDate = album.releaseDate
        platformIDs = [album.id.provider: album.id.value]
        highlightTrackTitles = []
        releaseType = ReleaseType.estimated(albumTitle: album.title, trackCount: album.trackCount)
    }
}

extension ArchiveRecordKey {
    /// 검색 결과가 가리키는 기록(ARC-003-A).
    public init(track: CatalogTrack) {
        self.init(kind: .track, title: track.title, artist: track.artist, albumTitle: track.albumTitle)
    }

    public init(album: CatalogAlbum) {
        self.init(kind: .album, title: album.title, artist: album.artist)
    }
}
