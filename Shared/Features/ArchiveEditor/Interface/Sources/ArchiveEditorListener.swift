import SharedArchiveDomain

@MainActor
public protocol ArchiveEditorListener: AnyObject {
    func didSaveArchiveItem(_ item: ArchiveItem)
    func didCloseArchiveEditor()
}
