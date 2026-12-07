import SharedSearchDomain

public enum SearchViewAction: Equatable, Sendable {
    case queryChanged(String)
    case trackTapped(id: CatalogID)
    case albumTapped(id: CatalogID)
    /// 검색하지 않고 빈 기록을 쓴다.
    case manualEntryTapped
    /// 뒤로 가기.
    case closeTapped
}
