import SharedArchiveDomain

public enum GenreMapViewAction: Equatable, Sendable {
    /// 화면이 보일 때마다 보낸다. 기록 저장 뒤 위계를 다시 판정한다(MAP-001).
    case appeared
    case retryTapped
    case genreTapped(id: String)
    case sheetDismissed
    /// 내 영역 시트의 기록 목록에서 고른 항목. 수정 화면을 연다(MAP-001).
    case archiveItemTapped(id: ArchiveItemID)
    /// 시트의 `여기서 디깅`(MAP-002-A).
    case digTapped
}
