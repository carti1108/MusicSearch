/// 검색어 하나에 대한 곡·앨범 검색 결과.
public struct CatalogSearchResult: Equatable, Sendable {
    public let tracks: [CatalogTrack]
    public let albums: [CatalogAlbum]

    public init(tracks: [CatalogTrack] = [], albums: [CatalogAlbum] = []) {
        self.tracks = tracks
        self.albums = albums
    }

    public var isEmpty: Bool { tracks.isEmpty && albums.isEmpty }
}
