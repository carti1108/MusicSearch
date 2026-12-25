import SharedArchiveDomain

/// 카탈로그에서 찾은 발매로 연결을 만들고, 저장한 연결로 카탈로그 ID를 되찾는다(DIG-006-E).
extension ReleaseLink {
    /// 발매를 낸 아티스트를 모르면(여러 아티스트의 모음집 등) nil.
    public init?(album: CatalogAlbum) {
        self.init(release: album.id, artist: album.artistID)
    }

    /// 곡이 실린 발매나 아티스트를 모르면 nil.
    /// 모음집은 발매를 낸 아티스트가 `Various Artists`라 곡을 부른 아티스트를 먼저 쓴다.
    /// - Parameter release: 곡을 찾은 발매. 곡에 없는 정보를 채운다.
    public init?(track: CatalogTrack, release: CatalogAlbum? = nil) {
        guard let releaseID = release?.id ?? track.albumID else { return nil }
        self.init(release: releaseID, artist: track.artistID ?? release?.artistID)
    }

    private init?(release: CatalogID, artist: CatalogID?) {
        guard let artist, artist.provider == release.provider else { return nil }
        self.init(provider: release.provider, releaseID: release.value, artistID: artist.value)
    }

    public var releaseCatalogID: CatalogID { CatalogID(provider: provider, value: releaseID) }
    public var artistCatalogID: CatalogID { CatalogID(provider: provider, value: artistID) }
}
