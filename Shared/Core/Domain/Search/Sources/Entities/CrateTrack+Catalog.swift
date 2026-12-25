import SharedArchiveDomain

extension CrateTrack {
    /// 디깅에서 고른 곡(DIG-004). 이미 아는 발매도 같이 넣어, 담은 곡에서 다시 디깅할 때 발매를 찾지 않는다(DIG-006-E).
    /// - Parameter release: 수록곡 목록을 펼친 발매. 곡에 없는 앨범 정보를 채운다.
    public init(track: CatalogTrack, release: CatalogAlbum? = nil) {
        let link = release.flatMap(ReleaseLink.init(album:)) ?? ReleaseLink(track: track)
        self.init(
            title: track.title,
            artist: track.artist,
            albumTitle: track.albumTitle ?? release?.title,
            artworkURL: track.artworkURL ?? release?.artworkURL,
            releaseDate: track.releaseDate ?? release?.releaseDate,
            platformIDs: [track.id.provider: track.id.value].merging(link?.platformIDs ?? [:]) { _, new in new }
        )
    }
}
