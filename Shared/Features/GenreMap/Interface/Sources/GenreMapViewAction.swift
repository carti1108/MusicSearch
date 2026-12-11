import SharedArchiveDomain
import SharedGenreMapDomain

public enum GenreMapViewAction: Equatable, Sendable {
    /// 화면이 보일 때마다 보낸다. 기록 저장 뒤 위계를 다시 판정한다(MAP-002).
    case appeared
    case retryTapped
    case scopeChanged(MapScope)
    case genreTapped(id: String)
    case sheetDismissed
    /// 내 영역 시트의 기록 목록에서 고른 항목. 수정 화면을 연다(MAP-001).
    case archiveItemTapped(id: ArchiveItemID)
    /// 내 영역은 "More", 미개척·원거리는 "들어보기"(MAP-001).
    case crateTapped
    case crateDismissedByUser
}
