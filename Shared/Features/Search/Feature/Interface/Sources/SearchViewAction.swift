import SharedSearchDomain

public enum SearchViewAction: Equatable, Sendable {
    case queryChanged(String)
    case trackTapped(id: CatalogID)
    case albumTapped(id: CatalogID)
}
