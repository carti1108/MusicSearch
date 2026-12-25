import SharedArchiveDomain

@MainActor
public protocol ArchiveListener: AnyObject {
    func didTapAdd()
    func didTapSearch()
    func didTapFolders()
    func didRequestCrate()
    /// 항목을 골라 수정 화면을 연다(ARC-004).
    func didSelectItem(_ item: ArchiveItem)
}
