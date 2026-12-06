import SharedArchiveDomain
import SharedFeatureArchiveFolderInterface

@MainActor
public final class FakeArchiveFolderListener: ArchiveFolderListener {
    public private(set) var selectedFolders: [FolderItem] = []
    public private(set) var closeCount = 0

    public init() {}

    public func didSelectFolder(_ folder: FolderItem) { selectedFolders.append(folder) }
    public func didCloseFolders() { closeCount += 1 }
}
