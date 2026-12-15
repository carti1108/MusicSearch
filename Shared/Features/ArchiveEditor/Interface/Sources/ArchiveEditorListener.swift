import SharedArchiveDomain

@MainActor
public protocol ArchiveEditorListener: AnyObject {
    func didSaveArchiveItem(_ item: ArchiveItem)
    func didCloseArchiveEditor()
    /// 수정 모드에서 기록을 지웠다(ARC-004). 시트를 닫고 목록을 다시 불러온다.
    func didDeleteArchiveItem(_ id: ArchiveItemID)
}
