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
struct ITunesMusicCatalogTests {
    @Test func 기기지역이JP일때_곡을검색하면_그지역으로20건을요청하고곡만돌려주는지() async throws {
        // given
        let transport = StubTransport([response(200, songJSON)])
        let catalog = ITunesMusicCatalog(transport: transport, deviceRegion: "JP")

        // when
        let tracks = try await catalog.searchTracks(matching: "slow dive")

        // then
        #expect(transport.requests == [HTTPRequest(method: .get, path: "/search?term=slow%20dive&entity=song&limit=20&country=jp")])
        #expect(tracks == [CatalogTrack(
            id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive",
            albumID: CatalogID(provider: "itunes", value: "55"), albumTitle: "Souvlaki",
            artworkURL: "https://a/100.jpg", previewURL: "https://p/1.m4a",
            releaseDate: CivilDate(year: 1993, month: 6, day: 1), genreName: "Alternative"
        )])
    }

    @Test func 앨범검색결과가있을때_앨범을검색하면_앨범으로돌려주는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"resultCount":1,"results":[{"wrapperType":"collection","collectionType":"Album","collectionId":55,
        "collectionName":"Souvlaki","artistName":"Slowdive","artworkUrl100":"https://a/100.jpg",
        "releaseDate":"1993-06-01T07:00:00Z","primaryGenreName":"Alternative","trackCount":10}]}
        """)])

        // when
        let albums = try await ITunesMusicCatalog(transport: transport, deviceRegion: "us").searchAlbums(matching: "souvlaki")

        // then
        #expect(transport.requests.map(\.path) == ["/search?term=souvlaki&entity=album&limit=20&country=us"])
        #expect(albums == [CatalogAlbum(
            id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
            artworkURL: "https://a/100.jpg", releaseDate: CivilDate(year: 1993, month: 6, day: 1),
            genreName: "Alternative", trackCount: 10
        )])
    }

    @Test func lookup결과에앨범과곡이섞여있을때_수록곡을조회하면_곡만돌려주는지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"resultCount":2,"results":[
         {"wrapperType":"collection","collectionId":55,"collectionName":"Souvlaki","artistName":"Slowdive"},
         {"wrapperType":"track","kind":"song","trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive"}
        ]}
        """)])
        let album = CatalogAlbum(id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive")

        // when
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "us").tracks(in: album)

        // then
        #expect(transport.requests.map(\.path) == ["/lookup?id=55&entity=song&limit=200&country=us"])
        #expect(tracks.map(\.title) == ["Alison"])
    }

    @Test func 기기지역스토어가0건일때_곡을검색하면_US로한번만다시검색하는지() async throws {
        // given
        let transport = StubTransport([response(200, emptyJSON), response(200, songJSON)])

        // when
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kr").searchTracks(matching: "x")

        // then
        #expect(transport.requests.map(\.path) == [
            "/search?term=x&entity=song&limit=20&country=kr",
            "/search?term=x&entity=song&limit=20&country=us",
        ])
        #expect(tracks.count == 1)
    }

    @Test func 기기지역이400미지원일때_곡을검색하면_US로다시검색하는지() async throws {
        // given
        let transport = StubTransport([response(400, "bad"), response(200, songJSON)])

        // when
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kp").searchTracks(matching: "x")

        // then
        #expect(transport.requests.count == 2)
        #expect(tracks.count == 1)
    }

    @Test func 기기지역이US이고0건일때_곡을검색하면_다시검색하지않는지() async throws {
        // given
        let transport = StubTransport([response(200, emptyJSON)])

        // when
        let tracks = try await ITunesMusicCatalog(transport: transport, deviceRegion: "US").searchTracks(matching: "x")

        // then
        #expect(transport.requests.count == 1)
        #expect(tracks.isEmpty)
    }

    @Test func US재검색도0건일때_앨범을검색하면_빈결과인지() async throws {
        // given
        let transport = StubTransport([response(200, emptyJSON), response(200, emptyJSON)])

        // when
        let albums = try await ITunesMusicCatalog(transport: transport, deviceRegion: "kr").searchAlbums(matching: "x")

        // then
        #expect(transport.requests.count == 2)
        #expect(albums.isEmpty)
    }

    @Test func 전송이나응답이실패했을때_다른출처로넘어가지않고오류를던지는지() async {
        // when / then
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
