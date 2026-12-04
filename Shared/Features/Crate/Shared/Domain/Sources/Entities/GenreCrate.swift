/// 세부장르 크레이트(MAP-002). 대표 앨범 최대 10건, 곡 최대 20건.
public struct GenreCrate: Equatable, Sendable {
    public let genre: CrateGenre
    public let albums: [CrateAlbum]
    public let tracks: [CrateTrack]

    public init(genre: CrateGenre, albums: [CrateAlbum], tracks: [CrateTrack]) {
        self.genre = genre
        self.albums = albums
        self.tracks = tracks
    }
}
