import SharedArchiveDomain
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain

@MainActor
public final class FakeMusicRecognitionListener: MusicRecognitionListener {
    public private(set) var selectedTracks: [CatalogTrack] = []
    public private(set) var openedItems: [ArchiveItem] = []
    public private(set) var closeCount = 0

    public init() {}

    public func didSelectTrack(_ track: CatalogTrack) { selectedTracks.append(track) }

    public func didSelectExistingRecord(_ item: ArchiveItem) { openedItems.append(item) }

    public func didCloseMusicRecognition() { closeCount += 1 }
}
