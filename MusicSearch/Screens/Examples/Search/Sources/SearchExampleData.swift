import SharedCommonDomain
import SharedSearchDomain

/// 검색 Example의 mock 결과. 검색어와 상관없이 같은 곡·앨범을 돌려준다.
enum SearchExampleData {
    static let result = CatalogSearchResult(
        tracks: [
            track("101", "Alison", "Slowdive", album: "Souvlaki"),
            track("102", "When the Sun Hits", "Slowdive", album: "Souvlaki"),
            track("103", "Only Shallow", "My Bloody Valentine", album: "Loveless"),
            track("104", "Sometimes", "My Bloody Valentine", album: "Loveless"),
        ],
        albums: [
            CatalogAlbum(
                id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
                releaseDate: CivilDate(year: 1993, month: 6, day: 1)
            ),
        ]
    )

    private static func track(_ id: String, _ title: String, _ artist: String, album: String) -> CatalogTrack {
        CatalogTrack(id: CatalogID(provider: "itunes", value: id), title: title, artist: artist, albumTitle: album)
    }
}
