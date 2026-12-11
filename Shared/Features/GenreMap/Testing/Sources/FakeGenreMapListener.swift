import SharedArchiveDomain
import SharedCrateDomain
import SharedFeatureGenreMapInterface

@MainActor
public final class FakeGenreMapListener: GenreMapListener {
    public private(set) var editRequestedItems: [ArchiveItem] = []
    public private(set) var archiveChangeCount = 0

    public init() {}

    public func didRequestEditArchiveItem(_ item: ArchiveItem) { editRequestedItems.append(item) }
    public func didChangeArchive() { archiveChangeCount += 1 }
}
