import SharedCommonDomain
@testable import SharedCrateData
import SharedCrateDomain
import Testing

@MainActor
private final class FakeCrateRemoteDataSource: CrateRemoteDataSource {
    private(set) var requests: [(genreID: String, app: MusicApp)] = []
    private let body: CrateBody

    init(body: CrateBody) {
        self.body = body
    }

    func crate(genreID: String, app: MusicApp) async throws(BackendError) -> CrateBody {
        requests.append((genreID, app))
        return body
    }
}

@MainActor
struct CrateRepositoryImplTests {
    @Test func 원격이크레이트를돌려줄때_크레이트를요청하면_도메인으로바꾸고모르는링크는버리는지() async throws {
        // given
        let remote = FakeCrateRemoteDataSource(body: CrateBody(
            genre: .init(id: "dream-pop", displayName: "Dream Pop"),
            albums: [.init(id: "al1", title: "Souvlaki", artist: "Slowdive", imageUrl: nil)],
            tracks: [
                .init(
                    id: "t1", title: "Alison", artist: "Slowdive", imageUrl: "https://img/1", thumbnailUrl: nil,
                    albumTitle: "Souvlaki", albumType: "album", releaseDate: "1993-06-01",
                    link: .init(url: "https://music.apple.com/x", kind: "track")
                ),
                .init(
                    id: "t2", title: "Only", artist: "Someone", imageUrl: nil, thumbnailUrl: nil, albumTitle: nil,
                    albumType: nil, releaseDate: nil, link: .init(url: "https://x", kind: "unknown")
                ),
            ]
        ))

        // when
        let crate = try await CrateRepositoryImpl(remote: remote).crate(genreID: "dream-pop", app: .appleMusic)

        // then
        #expect(remote.requests.map(\.genreID) == ["dream-pop"])
        #expect(crate.genre == CrateGenre(id: "dream-pop", displayName: "Dream Pop"))
        #expect(crate.albums == [CrateAlbum(id: "al1", title: "Souvlaki", artist: "Slowdive", imageURL: nil)])
        #expect(crate.tracks.count == 2)
        #expect(crate.tracks[0] == CrateTrack(
            id: "t1", title: "Alison", artist: "Slowdive", imageURL: "https://img/1", thumbnailURL: nil,
            albumTitle: "Souvlaki", albumType: "album", releaseDate: "1993-06-01",
            link: TrackLink(url: "https://music.apple.com/x", kind: .track)
        ))
        #expect(crate.tracks[1].link == nil)
    }
}
