import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface

@MainActor
public final class FakeArchiveEditorListener: ArchiveEditorListener {
    public private(set) var savedItems: [ArchiveItem] = []
    public private(set) var closeCount = 0

    public init() {}

    public func didSaveArchiveItem(_ item: ArchiveItem) { savedItems.append(item) }
    public func didCloseArchiveEditor() { closeCount += 1 }
}
