import SharedDomain
import SharedInfrastructure
import SharedSearchData
import SharedSearchDomain
import SharedTesting
import Testing

private let songJSON = """
{"resultCount":2,"results":[
 {"wrapperType":"track","kind":"song","trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive",
  "collectionName":"Souvlaki","artworkUrl100":"https://a/100.jpg","previewUrl":"https://p/1.m4a",
  "releaseDate":"1993-06-01T07:00:00Z","primaryGenreName":"Alternative"},
 {"wrapperType":"track","kind":"music-video","trackId":102,"trackName":"Video","artistName":"Slowdive"}
]}
"""
private let emptyJSON = #"{"resultCount":0,"results":[]}"#

@MainActor
@Suite("ITunesMusicCatalog")
struct ITunesMusicCatalogTests {
    @Test("곡 검색: 기기 지역으로 20건을 요청하고 곡만 도메인 타입으로 바꾼다")
    func searchTracks() async throws {
        // Given
        let transport = StubTransport([response(200, songJSON)])
        let catalog = ITunesMusicCatalog(transport: transport, deviceRegion: "JP")

        // When
        let tracks = try await catalog.searchTracks(matching: "slow dive")

        // Then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/search?term=slow%20dive&entity=song&limit=20&country=jp")])
        #expect(tracks == [CatalogTrack(
            id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive",
            albumID: CatalogID(provider: "itunes", value: "55"), albumTitle: "Souvlaki",
            artworkURL: "https://a/100.jpg", previewURL: "https://p/1.m4a",
            releaseDate: CivilDate(year: 1993, month: 6, day: 1), genreName: "Alternative"
        )])
    }

    @Test("앨범 검색")
    func searchAlbums() async throws {
        // Given
        let transport = StubTransport([response(200, """
        {"resultCount":1,"results":[{"wrapperType":"collection","collectionType":"Album","collectionId":55,
        "collectionName":"Souvlaki","artistName":"Slowdive","artworkUrl100":"https://a/100.jpg",
        "releaseDate":"1993-06-01T07:00:00Z","primaryGenreName":"Alternative","trackCount":10}]}
        """)])

        // When
        let albums = try await ITunesMusicCatalog(transport: transport, deviceRegion: "us").searchAlbums(matching: "souvlaki")

        // Then
        #expect(transport.requests.map(\.path) == ["/search?term=souvlaki&entity=album&limit=20&country=us"])
        #expect(albums == [CatalogAlbum(
            id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
            artworkURL: "https://a/100.jpg", releaseDate: CivilDate(year: 1993, month: 6, day: 1),
            genreName: "Alternative", trackCount: 10
        )])
    }

    @Test("앨범 수록곡: lookup 결과에서 곡만 쓴다")
    func albumTracks() async throws {
        // Given
        let transport = StubTransport([response(200, """
        {"resultCount":2,"results":[
         {"wrapperType":"collection","collectionId":55,"collectionName":"Souvlaki","artistName":"Slowdive"},
         {"wrapperType":"track","kind":"song","trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive"}
        ]}
        """)])
        let album = CatalogAlbum(id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive")

        // When
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "us").tracks(in: album)

        // Then
        #expect(transport.requests.map(\.path) == ["/lookup?id=55&entity=song&limit=200&country=us"])
        #expect(tracks.map(\.title) == ["Alison"])
    }

    @Test("0건이면 US로 한 번만 다시 검색한다(ARC-010, kr 스토어)")
    func retriesWithUSWhenEmpty() async throws {
        // Given
        let transport = StubTransport([response(200, emptyJSON), response(200, songJSON)])

        // When
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kr").searchTracks(matching: "x")

        // Then
        #expect(transport.requests.map(\.path) == [
            "/search?term=x&entity=song&limit=20&country=kr",
            "/search?term=x&entity=song&limit=20&country=us",
        ])
        #expect(tracks.count == 1)
    }

    @Test("400(미지원 지역)이면 US로 다시 검색한다")
    func retriesWithUSWhenRegionUnsupported() async throws {
        let transport = StubTransport([response(400, "bad"), response(200, songJSON)])
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kp").searchTracks(matching: "x")
        #expect(transport.requests.count == 2)
        #expect(tracks.count == 1)
    }

    @Test("기기 지역이 US면 0건이어도 다시 검색하지 않는다")
    func doesNotRetryWhenAlreadyUS() async throws {
        let transport = StubTransport([response(200, emptyJSON)])
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "US").searchTracks(matching: "x")
        #expect(transport.requests.count == 1)
        #expect(tracks.isEmpty)
    }

    @Test("US 재검색도 0건이면 빈 결과다")
    func emptyAfterRetry() async throws {
        let transport = StubTransport([response(200, emptyJSON), response(200, emptyJSON)])
        let albums = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kr").searchAlbums(matching: "x")
        #expect(transport.requests.count == 2)
        #expect(albums.isEmpty)
    }

    @Test("실패는 다른 출처로 넘어가지 않고 오류로 알린다")
    func failures() async {
        await #expect(throws: MusicCatalogError.unavailable) {
            try await ITunesMusicCatalog(transport: StubTransport([.failure(.unreachable)]), deviceRegion: "us").searchTracks(matching: "x")
        }
        await #expect(throws: MusicCatalogError.cancelled) {
            try await ITunesMusicCatalog(transport: StubTransport([.failure(.cancelled)]), deviceRegion: "us").searchTracks(matching: "x")
        }
        await #expect(throws: MusicCatalogError.unavailable) {
            try await ITunesMusicCatalog(transport: StubTransport([response(503, "")]), deviceRegion: "jp").searchTracks(matching: "x")
        }
        await #expect(throws: MusicCatalogError.unavailable) {
            try await ITunesMusicCatalog(transport: StubTransport([response(400, "")]), deviceRegion: "us").searchTracks(matching: "x")
        }
        await #expect(throws: MusicCatalogError.malformedResponse) {
            try await ITunesMusicCatalog(transport: StubTransport([response(200, "{")]), deviceRegion: "us").searchTracks(matching: "x")
        }
    }
}
