import SharedFeatureSearchInterface
import SharedSearchDomain

@MainActor
public final class FakeSearchListener: SearchListener {
    public private(set) var selectedTracks: [CatalogTrack] = []
    public private(set) var selectedAlbums: [CatalogAlbum] = []

    public init() {}

    public func didSelectTrack(_ track: CatalogTrack) { selectedTracks.append(track) }

    public func didSelectAlbum(_ album: CatalogAlbum) { selectedAlbums.append(album) }
}
