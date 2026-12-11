/// 세부장르 크레이트(MAP-002). 곡 최대 20건. 응답의 대표 앨범은 쓰지 않는다.
public struct GenreCrate: Equatable, Sendable {
    public let genre: CrateGenre
    public let tracks: [CrateTrack]

    public init(genre: CrateGenre, tracks: [CrateTrack]) {
        self.genre = genre
        self.tracks = tracks
    }
}
