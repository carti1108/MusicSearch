import SharedSearchDomain
import SharedSearchTesting
import Testing

@MainActor
struct FetchAlbumTracksUseCaseTests {
    @Test func 카탈로그가수록곡을돌려줄때_조회하면_그대로돌려주는지() async throws {
        // given
        let track = CatalogTrack(id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive")
        let album = CatalogAlbum(id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive")
        let useCase = FetchAlbumTracksUseCaseImpl(catalog: FakeMusicCatalog(albumTracks: .success([track])))

        // when
        let tracks = try await useCase.execute(album: album)

        // then
        #expect(tracks == [track])
    }
}
