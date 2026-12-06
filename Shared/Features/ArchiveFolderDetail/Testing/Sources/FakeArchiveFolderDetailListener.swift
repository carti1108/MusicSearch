import SharedArchiveDomain
import SharedFeatureArchiveFolderDetailInterface

@MainActor
public final class FakeArchiveFolderDetailListener: ArchiveFolderDetailListener {
    public private(set) var selectedFolders: [FolderItem] = []
    public private(set) var selectedItemIDs: [ArchiveItemID] = []
    public private(set) var closeCount = 0

    public init() {}

    public func didSelectFolder(_ folder: FolderItem) { selectedFolders.append(folder) }
    public func didSelectItem(_ item: ArchiveItem) { selectedItemIDs.append(item.id) }
    public func didCloseFolderDetail() { closeCount += 1 }
}
