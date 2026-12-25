import SharedArchiveDomain
import SharedFeatureSearchInterface
import SharedSearchDomain

@MainActor
public final class FakeSearchListener: SearchListener {
    public private(set) var selectedTracks: [CatalogTrack] = []
    public private(set) var selectedAlbums: [CatalogAlbum] = []
    public private(set) var manualEntryCount = 0
    public private(set) var musicRecognitionCount = 0
    public private(set) var closeCount = 0
    public private(set) var openedItems: [ArchiveItem] = []
    public private(set) var archiveChangeCount = 0

    public init() {}

    public func didSelectTrack(_ track: CatalogTrack) { selectedTracks.append(track) }

    public func didSelectAlbum(_ album: CatalogAlbum) { selectedAlbums.append(album) }

    public func didRequestManualEntry() { manualEntryCount += 1 }

    public func didRequestMusicRecognition() { musicRecognitionCount += 1 }

    public func didCloseSearch() { closeCount += 1 }

    public func didSelectExistingRecord(_ item: ArchiveItem) { openedItems.append(item) }

    public func didChangeArchive() { archiveChangeCount += 1 }
}
