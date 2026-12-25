import SharedSearchDomain
import SharedSearchTesting
import Testing

private let slowdive = CatalogID(provider: "itunes", value: "528315")

private func album(_ id: String, _ title: String) -> CatalogAlbum {
    CatalogAlbum(id: CatalogID(provider: "itunes", value: id), title: title, artist: "Slowdive", artistID: slowdive)
}

/// 같은 아티스트의 다른 앨범(DIG-003-C).
@MainActor
struct FetchArtistAlbumsUseCaseTests {
    @Test func 아티스트의앨범이여러개일때_가져오면_출발한발매만빼고순서대로돌려주는지() async throws {
        // given
        let catalog = FakeArtistAlbumCatalog(result: .success([
            album("1", "Pygmalion"), album("2", "Souvlaki"), album("3", "Just for a Day"),
        ]))

        // when
        let albums = try await FetchArtistAlbumsUseCaseImpl(catalog: catalog)
            .execute(artistID: slowdive, excluding: CatalogID(provider: "itunes", value: "2"))

        // then
        #expect(catalog.artistIDs == [slowdive])
        #expect(albums == [album("1", "Pygmalion"), album("3", "Just for a Day")])
    }

    @Test(arguments: [MusicCatalogError.unavailable, .rateLimited])
    func 조회가실패할때_가져오면_빈목록으로바꾸지않고오류를던지는지(failure: MusicCatalogError) async {
        // given
        let catalog = FakeArtistAlbumCatalog(result: .failure(failure))

        // when / then
        await #expect(throws: failure) {
            try await FetchArtistAlbumsUseCaseImpl(catalog: catalog)
                .execute(artistID: slowdive, excluding: CatalogID(provider: "itunes", value: "2"))
        }
    }
}
