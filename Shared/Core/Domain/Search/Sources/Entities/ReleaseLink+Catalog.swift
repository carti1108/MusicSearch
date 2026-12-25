import SharedArchiveDomain

/// 카탈로그에서 찾은 발매로 연결을 만들고, 저장한 연결로 카탈로그 ID를 되찾는다(DIG-006-E).
extension ReleaseLink {
    /// 발매를 낸 아티스트를 모르면(여러 아티스트의 모음집 등) nil.
    public init?(album: CatalogAlbum) {
        self.init(release: album.id, artist: album.artistID)
    }

    /// 곡이 실린 발매나 아티스트를 모르면 nil.
    public init?(track: CatalogTrack) {
        guard let albumID = track.albumID else { return nil }
        self.init(release: albumID, artist: track.artistID)
    }

    private init?(release: CatalogID, artist: CatalogID?) {
        guard let artist, artist.provider == release.provider else { return nil }
        self.init(provider: release.provider, releaseID: release.value, artistID: artist.value)
    }

    public var releaseCatalogID: CatalogID { CatalogID(provider: provider, value: releaseID) }
    public var artistCatalogID: CatalogID { CatalogID(provider: provider, value: artistID) }
}
