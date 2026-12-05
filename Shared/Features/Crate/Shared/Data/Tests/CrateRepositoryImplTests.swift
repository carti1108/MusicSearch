import SharedCrateData
import SharedCrateDomain
import SharedDomain
import SharedTesting
import Testing

@MainActor
struct CrateRepositoryImplTests {
    @Test func 서버가크레이트를돌려줄때_크레이트를요청하면_디코딩하고null필드는nil인지() async throws {
        // given
        let transport = StubTransport([response(200, """
        {"genre":{"id":"dream-pop","displayName":"Dream Pop"},
        "albums":[{"id":"al1","title":"Souvlaki","artist":"Slowdive","imageUrl":null}],
        "tracks":[
          {"id":"t1","mbid":null,"title":"Alison","artist":"Slowdive","imageUrl":"https://img/1","thumbnailUrl":null,
           "albumTitle":"Souvlaki","albumType":"album","releaseDate":"1993-06-01",
           "link":{"url":"https://music.apple.com/x","kind":"track"}},
          {"id":"t2","mbid":null,"title":"Only","artist":"Someone","imageUrl":null,"thumbnailUrl":null,
           "albumTitle":null,"albumType":null,"releaseDate":null,"link":null}
        ]}
        """)])

        // when
        let crate = try await CrateRepositoryImpl(transport: transport).crate(genreID: "dream-pop", app: .appleMusic)

        // then
        #expect(transport.requests.map(\.path) == ["/api/v1/genres/dream-pop/crate?app=apple-music"])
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

    @Test func 장르ID에예약문자가있을때_크레이트를요청하면_경로에퍼센트인코딩해넣는지() async throws {
        // given
        let transport = StubTransport([response(200, #"{"genre":{"id":"r&b","displayName":"R&B"},"albums":[],"tracks":[]}"#)])

        // when
        _ = try await CrateRepositoryImpl(transport: transport).crate(genreID: "r&b", app: .spotify)

        // then
        #expect(transport.requests.map(\.path) == ["/api/v1/genres/r%26b/crate?app=spotify"])
    }
}
