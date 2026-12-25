import SharedCommonDomain

/// 외부 카탈로그에서 찾은 앨범.
public struct CatalogAlbum: Equatable, Identifiable, Sendable {
    public let id: CatalogID
    public let title: String
    public let artist: String
    /// 앨범을 낸 아티스트. 출처가 주지 않으면 nil.
    public let artistID: CatalogID?
    public let artworkURL: String?
    public let releaseDate: CivilDate?
    public let genreName: String?
    public let trackCount: Int?

    public init(
        id: CatalogID,
        title: String,
        artist: String,
        artistID: CatalogID? = nil,
        artworkURL: String? = nil,
        releaseDate: CivilDate? = nil,
        genreName: String? = nil,
        trackCount: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.artistID = artistID
        self.artworkURL = artworkURL
        self.releaseDate = releaseDate
        self.genreName = genreName
        self.trackCount = trackCount
    }
}
