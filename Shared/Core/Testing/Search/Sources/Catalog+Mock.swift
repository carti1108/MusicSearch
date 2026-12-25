import SharedCommonDomain
import SharedSearchDomain

/// 화면 Example·테스트가 같이 쓰는 기본 검색 결과.
extension CatalogTrack {
    public static let mocks: [CatalogTrack] = [
        mock("101", "Alison", "Slowdive", album: "Souvlaki"),
        mock("102", "When the Sun Hits", "Slowdive", album: "Souvlaki"),
        mock("103", "Only Shallow", "my bloody valentine", album: "loveless"),
        mock("104", "Sometimes", "my bloody valentine", album: "loveless"),
    ]

    /// `CatalogAlbum.mocks[0]`(Souvlaki)의 수록곡.
    public static let souvlakiTracks: [CatalogTrack] = [
        "Alison", "Machine Gun", "40 Days", "Sing", "Here She Comes", "Souvlaki Space Station",
    ].enumerated().map { index, title in
        CatalogTrack(id: CatalogID(provider: "itunes", value: "\(200 + index)"), title: title, artist: "Slowdive")
    }

    private static func mock(_ id: String, _ title: String, _ artist: String, album: String) -> CatalogTrack {
        CatalogTrack(
            id: CatalogID(provider: "itunes", value: id), title: title, artist: artist, albumTitle: album,
            releaseDate: CivilDate(year: 1993, month: 5, day: 17)
        )
    }
}

extension CatalogAlbum {
    public static let mocks: [CatalogAlbum] = [
        CatalogAlbum(
            id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
            artworkURL: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/c2/a0/a4/c2a0a495-ec33-27f1-c6db-0dff1c3ba15d/dj.pzrqoswp.jpg/600x600bb.jpg",
            releaseDate: CivilDate(year: 1993, month: 5, day: 17),
            trackCount: 10
        ),
    ]
}

extension CatalogSearchResult {
    public static let mock = CatalogSearchResult(tracks: CatalogTrack.mocks, albums: CatalogAlbum.mocks)
}

extension RecognizedTrack {
    /// `CatalogTrack.mocks[0]`(Alison)을 가리키는 인식 결과.
    public static let mock = RecognizedTrack(title: "Alison", artist: "Slowdive")
}
