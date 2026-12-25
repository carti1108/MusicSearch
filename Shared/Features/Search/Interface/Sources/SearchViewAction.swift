import SharedSearchDomain

public enum SearchViewAction: Equatable, Sendable {
    case queryChanged(String)
    case trackTapped(id: CatalogID)
    case albumTapped(id: CatalogID)
    /// 행 오른쪽 하트. 빈 하트면 바로 저장, 채운 하트면 지우거나 기존 기록을 연다(ARC-003-D).
    case trackHeartTapped(id: CatalogID)
    case albumHeartTapped(id: CatalogID)
    /// 주변 음악을 인식해 곡을 찾는다(SRC-013).
    case recognizeMusicTapped
    /// 검색하지 않고 빈 기록을 쓴다.
    case manualEntryTapped
    /// 뒤로 가기.
    case closeTapped
}
