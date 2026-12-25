import SharedArchiveDomain

public enum ArchiveViewAction: Equatable, Sendable {
    /// 화면이 보일 때마다 보낸다. 목록을 다시 불러온다.
    case appeared
    case addTapped
    case searchTapped
    case foldersTapped
    /// 크레이트를 연다(DIG-004-J).
    case crateTapped
    case itemTapped(id: ArchiveItemID)
    /// 확인 없이 바로 지운다(ARC-005).
    case deleteTapped(id: ArchiveItemID)
    case filterChanged(ArchiveListFilter)
    /// 고른 보기는 기기에 저장한다(ARC-021).
    case displayModeChanged(ArchiveDisplayMode)
}
