import SharedSearchDomain
import SharedSearchTesting
import Testing

private let track = CatalogTrack(id: CatalogID(provider: "fake", value: "t1"), title: "Alison", artist: "Slowdive")
private let album = CatalogAlbum(id: CatalogID(provider: "fake", value: "a1"), title: "Souvlaki", artist: "Slowdive")

@MainActor
struct SearchCatalogUseCaseTests {
    @Test func 검색어앞뒤에공백이있을때_검색하면_공백을떼고곡과앨범을함께돌려주는지() async throws {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([track]), albums: .success([album]))
        let useCase = SearchCatalogUseCaseImpl(catalog: catalog)

        // when
        let result = try await useCase.execute(query: "  slowdive\n")

        // then
        #expect(result == CatalogSearchResult(tracks: [track], albums: [album]))
        #expect(catalog.queries == ["slowdive", "slowdive"])
    }

    @Test(arguments: ["", "   ", "\n\t"])
    func 검색어가공백뿐일때_검색하면_카탈로그를부르지않고빈결과를돌려주는지(query: String) async throws {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([track]))

        // when
        let result = try await SearchCatalogUseCaseImpl(catalog: catalog).execute(query: query)

        // then
        #expect(result.isEmpty)
        #expect(catalog.queries.isEmpty)
    }

    @Test func 빈카탈로그에서검색하면_isEmpty인지() async throws {
        // given / when
        let result = try await SearchCatalogUseCaseImpl(catalog: FakeMusicCatalog()).execute(query: "x")

        // then
        #expect(result.isEmpty)
    }

    @Test func 카탈로그가실패할때_검색하면_오류를그대로던지는지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .failure(.unavailable))

        // when / then
        await #expect(throws: MusicCatalogError.unavailable) {
            try await SearchCatalogUseCaseImpl(catalog: catalog).execute(query: "x")
        }
    }
}
