import SharedCommonDomain

public struct CrateTrack: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let artist: String
    public let imageURL: String?
    public let thumbnailURL: String?
    public let albumTitle: String?
    public let albumType: String?
    /// 서버가 준 문자열 그대로(`yyyy-MM-dd`).
    public let releaseDate: String?
    public let link: TrackLink?

    public init(
        id: String,
        title: String,
        artist: String,
        imageURL: String? = nil,
        thumbnailURL: String? = nil,
        albumTitle: String? = nil,
        albumType: String? = nil,
        releaseDate: String? = nil,
        link: TrackLink? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.imageURL = imageURL
        self.thumbnailURL = thumbnailURL
        self.albumTitle = albumTitle
        self.albumType = albumType
        self.releaseDate = releaseDate
        self.link = link
    }
}
