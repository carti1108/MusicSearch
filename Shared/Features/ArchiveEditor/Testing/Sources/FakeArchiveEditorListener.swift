import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface

@MainActor
public final class FakeArchiveEditorListener: ArchiveEditorListener {
    public private(set) var savedItems: [ArchiveItem] = []
    public private(set) var closeCount = 0
    public private(set) var deletedIDs: [ArchiveItemID] = []
    public private(set) var diggingItems: [ArchiveItem] = []

    public init() {}

    public func didSaveArchiveItem(_ item: ArchiveItem) { savedItems.append(item) }
    public func didCloseArchiveEditor() { closeCount += 1 }
    public func didDeleteArchiveItem(_ id: ArchiveItemID) { deletedIDs.append(id) }
    public func didRequestDigging(from item: ArchiveItem) { diggingItems.append(item) }
}
