import SharedArchiveDomain

@MainActor
public protocol ArchiveFolderListener: AnyObject {
    func didSelectFolder(_ folder: FolderItem)
    func didCloseFolders()
}
