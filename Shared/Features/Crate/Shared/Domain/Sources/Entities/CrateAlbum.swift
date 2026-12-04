public struct CrateAlbum: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let artist: String
    public let imageURL: String?

    public init(id: String, title: String, artist: String, imageURL: String?) {
        self.id = id
        self.title = title
        self.artist = artist
        self.imageURL = imageURL
    }
}
