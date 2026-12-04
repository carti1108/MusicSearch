import SharedCrateData
import SharedCrateDomain
import SharedDomain
import SharedTesting
import Testing

@MainActor
@Suite("CrateRepositoryImpl")
struct CrateRepositoryImplTests {
    @Test("크레이트를 디코딩한다. null 필드는 nil이 된다")
    func decodesCrate() async throws {
        // Given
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

        // When
        let crate = try await CrateRepositoryImpl(transport: transport).crate(genreID: "dream-pop", app: .appleMusic)

        // Then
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

    @Test("장르 ID는 경로에 퍼센트 인코딩해 넣는다")
    func encodesGenreIDInPath() async throws {
        let transport = StubTransport([response(200, #"{"genre":{"id":"r&b","displayName":"R&B"},"albums":[],"tracks":[]}"#)])
        _ = try await CrateRepositoryImpl(transport: transport).crate(genreID: "r&b", app: .spotify)
        #expect(transport.requests.map(\.path) == ["/api/v1/genres/r%26b/crate?app=spotify"])
    }
}
