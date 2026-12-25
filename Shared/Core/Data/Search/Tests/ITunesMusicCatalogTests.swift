import SharedCommonDomain
@testable import SharedSearchData
import SharedSearchDomain
import Testing

/// 정해 둔 결과를 순서대로 돌려주고 받은 요청을 기록한다.
@MainActor
private final class StubITunesRemoteDataSource: ITunesRemoteDataSource {
    struct Request: Equatable {
        let kind: String
        let value: String
        let entity: ITunesEntity
        let limit: Int
        let country: String
    }

    private(set) var requests: [Request] = []
    private var results: [Result<ITunesBody, ITunesRemoteError>]

    init(_ results: [Result<ITunesBody, ITunesRemoteError>]) {
        self.results = results
    }

    func search(term: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try next(Request(kind: "search", value: term, entity: entity, limit: limit, country: country))
    }

    func lookup(id: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try next(Request(kind: "lookup", value: id, entity: entity, limit: limit, country: country))
    }

    private func next(_ request: Request) throws(ITunesRemoteError) -> ITunesBody {
        requests.append(request)
        guard !results.isEmpty else { throw .unreachable }
        return try results.removeFirst().get()
    }
}

private func song(_ id: Int64, _ title: String) -> ITunesResult {
    ITunesResult(
        wrapperType: "track", kind: "song", artistId: 528315, trackId: id, collectionId: 55, trackName: title, collectionName: "Souvlaki",
        artistName: "Slowdive", artworkUrl100: "https://a/100.jpg", previewUrl: "https://p/1.m4a",
        releaseDate: "1993-06-01T07:00:00Z", primaryGenreName: "Alternative", trackCount: nil
    )
}

private func album(_ id: Int64, artistID: Int64 = 528315) -> ITunesResult {
    ITunesResult(
        wrapperType: "collection", kind: nil, artistId: artistID, trackId: nil, collectionId: id, trackName: nil, collectionName: "Souvlaki",
        artistName: "Slowdive", artworkUrl100: nil, previewUrl: nil, releaseDate: "1993-06-01T07:00:00Z",
        primaryGenreName: "Alternative", trackCount: 10
    )
}

private let musicVideo = ITunesResult(
    wrapperType: "track", kind: "music-video", artistId: nil, trackId: 102, collectionId: nil, trackName: "Video", collectionName: nil,
    artistName: "Slowdive", artworkUrl100: nil, previewUrl: nil, releaseDate: nil, primaryGenreName: nil, trackCount: nil
)

/// 아티스트로 조회하면 앨범이 없어도 맨 앞에 붙는 아티스트 행.
private let artistRow = ITunesResult(
    wrapperType: "artist", kind: nil, artistId: 528315, trackId: nil, collectionId: nil, trackName: nil, collectionName: nil,
    artistName: "Slowdive", artworkUrl100: nil, previewUrl: nil, releaseDate: nil, primaryGenreName: "Alternative", trackCount: nil
)

private let slowdive = CatalogID(provider: "itunes", value: "528315")

private let empty = ITunesBody(results: [])

@MainActor
struct ITunesMusicCatalogTests {
    @Test func 기기지역이JP일때_곡을검색하면_그지역으로20건을요청하고곡만돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(ITunesBody(results: [song(101, "Alison"), musicVideo]))])

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "JP").searchTracks(matching: "slow dive")

        // then
        #expect(remote.requests == [.init(kind: "search", value: "slow dive", entity: .song, limit: 20, country: "jp")])
        #expect(tracks == [CatalogTrack(
            id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive", artistID: slowdive,
            albumID: CatalogID(provider: "itunes", value: "55"), albumTitle: "Souvlaki",
            artworkURL: "https://a/100.jpg", previewURL: "https://p/1.m4a",
            releaseDate: CivilDate(year: 1993, month: 6, day: 1), genreName: "Alternative"
        )])
    }

    @Test func 커버가100픽셀주소일때_곡과앨범을검색하면_600픽셀커버로돌려주는지() async throws {
        // given
        let small = "https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/100x100bb.jpg"
        let large = "https://is1-ssl.mzstatic.com/image/thumb/Music/a.jpg/600x600bb.jpg"
        let track = ITunesResult(
            wrapperType: "track", kind: "song", artistId: nil, trackId: 1, collectionId: nil, trackName: "Alison", collectionName: nil,
            artistName: "Slowdive", artworkUrl100: small, previewUrl: nil, releaseDate: nil, primaryGenreName: nil, trackCount: nil
        )
        let collection = ITunesResult(
            wrapperType: "collection", kind: nil, artistId: nil, trackId: nil, collectionId: 2, trackName: nil, collectionName: "Souvlaki",
            artistName: "Slowdive", artworkUrl100: small, previewUrl: nil, releaseDate: nil, primaryGenreName: nil, trackCount: nil
        )

        // when
        let catalog = ITunesMusicCatalog(
            remote: StubITunesRemoteDataSource([.success(ITunesBody(results: [track])), .success(ITunesBody(results: [collection]))]),
            deviceRegion: "us"
        )
        let tracks = try await catalog.searchTracks(matching: "alison")
        let albums = try await catalog.searchAlbums(matching: "souvlaki")

        // then
        #expect(tracks.map(\.artworkURL) == [large])
        #expect(albums.map(\.artworkURL) == [large])
    }

    @Test func 앨범검색결과가있을때_앨범을검색하면_앨범으로돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(ITunesBody(results: [album(55)]))])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "us").searchAlbums(matching: "souvlaki")

        // then
        #expect(remote.requests == [.init(kind: "search", value: "souvlaki", entity: .album, limit: 20, country: "us")])
        #expect(albums == [CatalogAlbum(
            id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive", artistID: slowdive,
            artworkURL: nil, releaseDate: CivilDate(year: 1993, month: 6, day: 1),
            genreName: "Alternative", trackCount: 10
        )])
    }

    @Test func 기기지역스토어가0건일때_장르로발매를찾으면_US에서50건을다시요청하는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(empty), .success(ITunesBody(results: [album(55)]))])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").albums(matchingGenre: "shoegaze")

        // then
        #expect(remote.requests == ["kr", "us"].map {
            .init(kind: "search", value: "shoegaze", entity: .album, limit: 50, country: $0)
        })
        #expect(albums.map(\.id.value) == ["55"])
    }

    @Test func 곡과뮤직비디오가섞여있을때_장르로곡을찾으면_50건을요청하고곡만돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(ITunesBody(results: [song(101, "Alison"), musicVideo]))])

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "us").tracks(matchingGenre: "shoegaze")

        // then
        #expect(remote.requests == [.init(kind: "search", value: "shoegaze", entity: .song, limit: 50, country: "us")])
        #expect(tracks.map(\.title) == ["Alison"])
    }

    @Test func lookup결과에앨범과곡이섞여있을때_수록곡을조회하면_200건을요청하고곡만돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(ITunesBody(results: [album(55), song(101, "Alison")]))])
        let target = CatalogAlbum(id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive")

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "us").tracks(in: target)

        // then
        #expect(remote.requests == [.init(kind: "lookup", value: "55", entity: .song, limit: 200, country: "us")])
        #expect(tracks.map(\.title) == ["Alison"])
    }

    @Test func lookup결과에아티스트와앨범이섞여있을때_아티스트의앨범을조회하면_200건을요청하고앨범만돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(ITunesBody(results: [artistRow, album(55), album(56)]))])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "JP").albums(byArtist: slowdive)

        // then
        #expect(remote.requests == [.init(kind: "lookup", value: "528315", entity: .album, limit: 200, country: "jp")])
        #expect(albums.map(\.id.value) == ["55", "56"])
    }

    @Test func 다른아티스트의피처링발매가섞여있을때_아티스트의앨범을조회하면_그아티스트의앨범만돌려주는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([
            .success(ITunesBody(results: [artistRow, album(55), album(70, artistID: 273426570), album(56)])),
        ])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "us").albums(byArtist: slowdive)

        // then
        #expect(albums.map(\.id.value) == ["55", "56"])
    }

    @Test func 기기지역스토어에다른아티스트의발매만있을때_아티스트의앨범을조회하면_US로다시조회하는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([
            .success(ITunesBody(results: [artistRow, album(70, artistID: 273426570)])),
            .success(ITunesBody(results: [artistRow, album(55)])),
        ])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").albums(byArtist: slowdive)

        // then
        #expect(remote.requests.map(\.country) == ["kr", "us"])
        #expect(albums.map(\.id.value) == ["55"])
    }

    @Test func 기기지역스토어에아티스트행만있을때_아티스트의앨범을조회하면_US로다시조회하는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([
            .success(ITunesBody(results: [artistRow])), .success(ITunesBody(results: [artistRow, album(55)])),
        ])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").albums(byArtist: slowdive)

        // then
        #expect(remote.requests.map(\.country) == ["kr", "us"])
        #expect(albums.map(\.id.value) == ["55"])
    }

    @Test(arguments: [
        (ITunesRemoteError.unreachable, MusicCatalogError.unavailable),
        (.rateLimited, .rateLimited),
    ])
    func 원격이실패했을때_아티스트의앨범을조회하면_다시묻지않고오류로바꾸는지(
        failure: ITunesRemoteError, expected: MusicCatalogError
    ) async {
        // given
        let remote = StubITunesRemoteDataSource([.failure(failure), .success(ITunesBody(results: [album(55)]))])

        // when / then
        await #expect(throws: expected) {
            try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").albums(byArtist: slowdive)
        }
    }

    @Test func 기기지역스토어가0건일때_곡을검색하면_US로한번만다시검색하는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(empty), .success(ITunesBody(results: [song(101, "Alison")]))])

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").searchTracks(matching: "x")

        // then
        #expect(remote.requests.map(\.country) == ["kr", "us"])
        #expect(tracks.count == 1)
    }

    @Test func 기기지역이미지원일때_곡을검색하면_US로다시검색하는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.failure(.unsupportedRegion), .success(ITunesBody(results: [song(101, "Alison")]))])

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kp").searchTracks(matching: "x")

        // then
        #expect(remote.requests.map(\.country) == ["kp", "us"])
        #expect(tracks.count == 1)
    }

    @Test func 기기지역이US이고0건일때_곡을검색하면_다시검색하지않는지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(empty)])

        // when
        let tracks = try await ITunesMusicCatalog(remote: remote, deviceRegion: "US").searchTracks(matching: "x")

        // then
        #expect(remote.requests.count == 1)
        #expect(tracks.isEmpty)
    }

    @Test func US재검색도0건일때_앨범을검색하면_빈결과인지() async throws {
        // given
        let remote = StubITunesRemoteDataSource([.success(empty), .success(empty)])

        // when
        let albums = try await ITunesMusicCatalog(remote: remote, deviceRegion: "kr").searchAlbums(matching: "x")

        // then
        #expect(remote.requests.count == 2)
        #expect(albums.isEmpty)
    }

    @Test(arguments: [
        (ITunesRemoteError.unreachable, "us", MusicCatalogError.unavailable),
        (.cancelled, "us", .cancelled),
        (.badStatus, "jp", .unavailable),
        (.rateLimited, "jp", .rateLimited),
        (.unsupportedRegion, "us", .unavailable),
        (.malformedResponse, "us", .malformedResponse),
    ])
    func 원격이실패했을때_곡을검색하면_다른출처로넘어가지않고검색오류로바꾸는지(
        failure: ITunesRemoteError, region: String, expected: MusicCatalogError
    ) async {
        // given
        let remote = StubITunesRemoteDataSource([.failure(failure)])

        // when / then
        await #expect(throws: expected) {
            try await ITunesMusicCatalog(remote: remote, deviceRegion: region).searchTracks(matching: "x")
        }
    }
}
