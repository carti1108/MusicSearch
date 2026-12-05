import SharedArchiveDomain

@MainActor
public protocol ArchiveFolderDetailListener: AnyObject {
    /// 하위 폴더로 들어간다(ARC-007).
    func didSelectFolder(_ folder: FolderItem)
    func didSelectItem(_ item: ArchiveItem)
    func didCloseFolderDetail()
}
