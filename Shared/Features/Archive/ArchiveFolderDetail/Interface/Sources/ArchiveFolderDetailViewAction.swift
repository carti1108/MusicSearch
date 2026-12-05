import SharedArchiveDomain

public enum ArchiveFolderDetailViewAction: Equatable, Sendable {
    case appeared
    case folderTapped(FolderType)
    case itemTapped(id: ArchiveItemID)
    /// 닫으면 진행 중인 내보내기를 취소한다(ARC-013).
    case closeTapped
    case exportTapped
    case alertConfirmed
    case alertCancelled
}
