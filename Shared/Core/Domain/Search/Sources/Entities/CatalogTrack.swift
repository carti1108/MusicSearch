import SharedCommonDomain

/// 외부 카탈로그에서 찾은 곡. 출처에 묶이지 않는 모양이다.
public struct CatalogTrack: Equatable, Identifiable, Sendable {
    public let id: CatalogID
    public let title: String
    public let artist: String
    /// 곡을 부른 아티스트. 출처가 주지 않으면 nil.
    public let artistID: CatalogID?
    public let albumID: CatalogID?
    public let albumTitle: String?
    public let artworkURL: String?
    /// 30초 미리듣기 주소(COM-009-H).
    public let previewURL: String?
    public let releaseDate: CivilDate?
    public let genreName: String?

    public init(
        id: CatalogID,
        title: String,
        artist: String,
        artistID: CatalogID? = nil,
        albumID: CatalogID? = nil,
        albumTitle: String? = nil,
        artworkURL: String? = nil,
        previewURL: String? = nil,
        releaseDate: CivilDate? = nil,
        genreName: String? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.artistID = artistID
        self.albumID = albumID
        self.albumTitle = albumTitle
        self.artworkURL = artworkURL
        self.previewURL = previewURL
        self.releaseDate = releaseDate
        self.genreName = genreName
    }
}
