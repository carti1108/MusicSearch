import SharedCrateDomain
import SharedFeatureGenreCrateInterface

@MainActor
public final class FakeGenreCrateListener: GenreCrateListener {
    public private(set) var archivedTracks: [(track: CrateTrack, genre: CrateGenre)] = []
    public private(set) var archivedAlbums: [(album: CrateAlbum, genre: CrateGenre)] = []
    public private(set) var closeCount = 0

    public init() {}

    public func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre) { archivedTracks.append((track, genre)) }
    public func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre) { archivedAlbums.append((album, genre)) }
    public func didCloseGenreCrate() { closeCount += 1 }
}
