import SharedArchiveDomain
import SharedFeatureGenreCrateInterface

@MainActor
public final class FakeGenreCrateListener: GenreCrateListener {
    public private(set) var archiveChangeCount = 0
    public private(set) var closeCount = 0
    public private(set) var openedItems: [ArchiveItem] = []

    public init() {}

    public func didChangeArchive() { archiveChangeCount += 1 }
    public func didCloseGenreCrate() { closeCount += 1 }
    public func didRequestOpenArchiveItem(_ item: ArchiveItem) { openedItems.append(item) }
}
