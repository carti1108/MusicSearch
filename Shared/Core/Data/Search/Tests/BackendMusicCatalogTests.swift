import SharedCommonDomain
@testable import SharedSearchData
import SharedSearchDomain
import Testing

/// 정해 둔 결과를 돌려주고 받은 요청을 기록한다.
@MainActor
private final class StubSearchRemoteDataSource: SearchRemoteDataSource {
    private(set) var requests: [String] = []
    var tracks = TrackSearchBody(tracks: [])
    var albums = AlbumSearchBody(albums: [])
    var albumTracks = AlbumTracksBody(tracks: [])
    var error: BackendError?

    func searchTracks(query: String, market: String) async throws(BackendError) -> TrackSearchBody {
        requests.append("tracks|\(query)|\(market)")
        if let error { throw error }
        return tracks
    }

    func searchAlbums(query: String, market: String) async throws(BackendError) -> AlbumSearchBody {
        requests.append("albums|\(query)|\(market)")
        if let error { throw error }
        return albums
    }

    func albumTracks(albumID: String, market: String) async throws(BackendError) -> AlbumTracksBody {
        requests.append("albumTracks|\(albumID)|\(market)")
        if let error { throw error }
        return albumTracks
    }
}

private let spotify = BackendMusicCatalog.provider

@MainActor
struct BackendMusicCatalogTests {
    private let remote = StubSearchRemoteDataSource()

    @Test func 기기지역이kr일때_곡을검색하면_대문자지역으로묻고spotify곡으로돌려주는지() async throws {
        // given
        remote.tracks = TrackSearchBody(tracks: [.init(
            id: "t1", title: "Alison", artist: "Slowdive", albumId: "a1", albumTitle: "Souvlaki",
            artworkUrl: "https://i/a.jpg", releaseDate: "1993-05-17"
        )])

        // when
        let tracks = try await BackendMusicCatalog(remote: remote, deviceRegion: "kr").searchTracks(matching: "alison")

        // then
        #expect(remote.requests == ["tracks|alison|KR"])
        #expect(tracks == [CatalogTrack(
            id: CatalogID(provider: spotify, value: "t1"), title: "Alison", artist: "Slowdive",
            albumID: CatalogID(provider: spotify, value: "a1"), albumTitle: "Souvlaki",
            artworkURL: "https://i/a.jpg", releaseDate: CivilDate(year: 1993, month: 5, day: 17)
        )])
    }

    @Test func 발매일이연도나연월뿐일때_앨범을검색하면_그달이나그해첫날로채우는지() async throws {
        // given
        remote.albums = AlbumSearchBody(albums: [
            .init(id: "a1", title: "Souvlaki", artist: "Slowdive", artworkUrl: nil, releaseDate: "1993", trackCount: 10, albumType: "album"),
            .init(id: "a2", title: "Outside", artist: "Slowdive", artworkUrl: nil, releaseDate: "1993-05", trackCount: 4, albumType: "single"),
        ])

        // when
        let albums = try await BackendMusicCatalog(remote: remote, deviceRegion: "us").searchAlbums(matching: "slowdive")

        // then
        #expect(albums.map(\.releaseDate) == [CivilDate(year: 1993, month: 1, day: 1), CivilDate(year: 1993, month: 5, day: 1)])
        #expect(albums.map(\.trackCount) == [10, 4])
        #expect(albums.map(\.id) == [CatalogID(provider: spotify, value: "a1"), CatalogID(provider: spotify, value: "a2")])
    }

    @Test func 앨범을골랐을때_수록곡을가져오면_앨범정보를채운곡으로돌려주는지() async throws {
        // given
        remote.albumTracks = AlbumTracksBody(tracks: [.init(id: "t1", title: "Alison", artist: "Slowdive")])
        let album = CatalogAlbum(
            id: CatalogID(provider: spotify, value: "a1"), title: "Souvlaki", artist: "Slowdive",
            artworkURL: "https://i/a.jpg", releaseDate: CivilDate(year: 1993, month: 5, day: 17)
        )

        // when
        let tracks = try await BackendMusicCatalog(remote: remote, deviceRegion: "us").tracks(in: album)

        // then
        #expect(remote.requests == ["albumTracks|a1|US"])
        #expect(tracks == [CatalogTrack(
            id: CatalogID(provider: spotify, value: "t1"), title: "Alison", artist: "Slowdive",
            albumID: album.id, albumTitle: "Souvlaki", artworkURL: "https://i/a.jpg", releaseDate: album.releaseDate
        )])
    }

    @Test func 서버가실패하거나연결이끊기면_검색하면_사용할수없음으로알리는지() async {
        // given
        remote.error = .unreachable

        // when / then
        await #expect(throws: MusicCatalogError.unavailable) {
            try await BackendMusicCatalog(remote: remote, deviceRegion: "us").searchTracks(matching: "alison")
        }
    }

    @Test func 요청이취소되면_검색하면_취소로알리는지() async {
        // given
        remote.error = .cancelled

        // when / then
        await #expect(throws: MusicCatalogError.cancelled) {
            try await BackendMusicCatalog(remote: remote, deviceRegion: "us").searchAlbums(matching: "souvlaki")
        }
    }
}
