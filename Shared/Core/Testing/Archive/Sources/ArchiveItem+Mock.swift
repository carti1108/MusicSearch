import SharedArchiveDomain
import SharedCommonDomain

/// 화면 Example·테스트가 같이 쓰는 기본 기록. 커버는 iTunes 아트워크 URL이다.
extension ArchiveItem {
    public static let mocks: [ArchiveItem] = [
        mock("souvlaki", listened: utc(2026, 12, 3), "Souvlaki", "Slowdive", ["shoegaze", "dream-pop"], rating: 4.5,
             artwork: "Music125/v4/c2/a0/a4/c2a0a495-ec33-27f1-c6db-0dff1c3ba15d/dj.pzrqoswp.jpg"),
        mock("loveless", listened: utc(2026, 12, 1), "loveless", "my bloody valentine", ["shoegaze"], rating: 5,
             artwork: "Music221/v4/4c/e1/51/4ce15131-7ac5-daf5-bf62-0202f27d691d/887830015998.png"),
        mock("heaven-or-las-vegas", listened: utc(2026, 11, 24), "Heaven or Las Vegas", "Cocteau Twins", ["dream-pop"], rating: 4.5,
             artwork: "Music116/v4/76/cd/61/76cd61e7-0714-dce5-c48e-0f05f8fcb84b/652637001280.png"),
        mock("bloom", listened: utc(2026, 11, 12), "Bloom", "Beach House", ["dream-pop"], rating: 4,
             artwork: "Music115/v4/8b/b7/08/8bb7086b-cdb5-1ffe-926b-e7637bda6a0d/BeachHouse_Bloom_iTunes.jpg"),
        mock("in-rainbows", listened: utc(2026, 11, 2), "In Rainbows", "Radiohead", ["art-rock"], rating: 4.5,
             artwork: "Music126/v4/dd/50/c7/dd50c790-99ac-d3d0-5ab8-e3891fb8fd52/634904032463.png"),
        mock("agaetis-byrjun", listened: utc(2026, 10, 19), "Ágætis byrjun", "Sigur Rós", ["post-rock"], rating: 4,
             artwork: "Music114/v4/f7/34/fd/f734fd6c-aeca-8052-825c-706d1c665a8b/190296941856.jpg"),
        mock("dummy", listened: utc(2026, 10, 8), "Dummy", "Portishead", ["trip-hop"], rating: 4.5,
             artwork: "Music115/v4/c1/71/93/c1719342-df7d-e9c5-c87c-53dae5afb289/00042282855329.rgb.jpg"),
        mock("so-tonight", listened: utc(2026, 9, 27), "So Tonight That I Might See", "Mazzy Star", ["dream-pop"], rating: 3.5,
             artwork: "Music116/v4/0f/03/ea/0f03ead1-d1eb-27fd-0734-b257b515692f/13UABIM59278.rgb.jpg"),
        mock("pacific", listened: utc(2026, 9, 5), "PACIFIC", "Haruomi Hosono, Shigeru Suzuki & Tatsuro Yamashita", ["city-pop"], rating: 4,
             artwork: "Music124/v4/71/26/d8/7126d88b-7cf5-5ba5-7043-f1d26a8dd87f/jacket_MHXX00766B00Z_550.jpg"),
        // 흰 커버. 밝은 아트에서 배경·글자 대비를 보는 용도.
        mock("white-album", listened: utc(2026, 8, 20), "The Beatles (The White Album)", "The Beatles", ["rock"], rating: 4.5,
             artwork: "Music115/v4/fa/5b/89/fa5b898d-bad6-e053-4195-260e5c74f2bb/00602567725466.rgb.jpg"),
    ]

    private static func mock(
        _ id: String,
        listened: Timestamp,
        _ title: String,
        _ artist: String,
        _ genreIDs: [String],
        rating: Double,
        artwork: String
    ) -> ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID(id), kind: .album, title: title, artist: artist, genreIDs: genreIDs, rating: rating,
            listenDate: listened,
            artworkURL: "https://is1-ssl.mzstatic.com/image/thumb/\(artwork)/600x600bb.jpg"
        )
    }
}

/// 기록 시트가 받는 기본 세부장르 제안.
extension GenreSuggestion {
    public static let mocks: [GenreSuggestion] = [
        GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock"),
        GenreSuggestion(id: "dream-pop", displayName: "Dream Pop", categoryId: "pop"),
    ]
}
