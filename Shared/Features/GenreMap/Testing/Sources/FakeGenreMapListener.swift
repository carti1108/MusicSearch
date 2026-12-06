import SharedCrateDomain
import SharedFeatureGenreMapInterface

@MainActor
public final class FakeGenreMapListener: GenreMapListener {
    public private(set) var filterGenreIDs: [String] = []
    public private(set) var archivedTracks: [(track: CrateTrack, genre: CrateGenre)] = []
    public private(set) var archivedAlbums: [(album: CrateAlbum, genre: CrateGenre)] = []

    public init() {}

    public func didRequestArchiveFilter(genreID: String) { filterGenreIDs.append(genreID) }
    public func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre) { archivedTracks.append((track, genre)) }
    public func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre) { archivedAlbums.append((album, genre)) }
}
