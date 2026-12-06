import SharedGenreMapDomain

public enum GenreMapViewAction: Equatable, Sendable {
    /// 화면이 보일 때마다 보낸다. 기록 저장 뒤 위계를 다시 판정한다(MAP-002).
    case appeared
    case retryTapped
    case scopeChanged(MapScope)
    case genreTapped(id: String)
    case sheetDismissed
    /// 내 영역 시트에서만 쓴다.
    case archiveFilterTapped
    /// 미개척·원거리 시트에서만 쓴다.
    case crateTapped
    case crateDismissedByUser
}
