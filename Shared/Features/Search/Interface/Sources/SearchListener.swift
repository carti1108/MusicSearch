import SharedSearchDomain

@MainActor
public protocol SearchListener: AnyObject {
    func didSelectTrack(_ track: CatalogTrack)
    func didSelectAlbum(_ album: CatalogAlbum)
}
