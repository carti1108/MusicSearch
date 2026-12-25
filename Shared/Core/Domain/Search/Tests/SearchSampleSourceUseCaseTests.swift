import SharedArchiveDomain
import SharedSearchDomain
import SharedSearchTesting
import Testing

private let funkyDrummer = CatalogTrack(
    id: CatalogID(provider: "itunes", value: "301"), title: "Funky Drummer", artist: "James Brown"
)

/// 적어 둔 샘플 원곡 찾기(DIG-003-C, DIG-007).
@MainActor
struct SearchSampleSourceUseCaseTests {
    @Test(arguments: [
        ("James Brown", "Funky Drummer", "Funky Drummer James Brown"),
        ("James Brown", "", "James Brown"),
        ("", "Funky Drummer", "Funky Drummer"),
    ])
    func 샘플원곡을적었을때_찾으면_적은칸으로곡을검색하는지(artist: String, title: String, query: String) async throws {
        // given
        let source = try #require(SampleSource(artist: artist, title: title))
        let catalog = FakeMusicCatalog(tracks: .success([funkyDrummer]))

        // when
        let tracks = try await SearchSampleSourceUseCaseImpl(catalog: catalog).execute(source)

        // then
        #expect(catalog.queries == [query])
        #expect(tracks == [funkyDrummer])
    }

    @Test func 검색이실패할때_찾으면_빈목록으로바꾸지않고오류를던지는지() async throws {
        // given
        let source = try #require(SampleSource(artist: "James Brown", title: "Funky Drummer"))
        let useCase = SearchSampleSourceUseCaseImpl(catalog: FakeMusicCatalog(tracks: .failure(.rateLimited)))

        // when / then
        await #expect(throws: MusicCatalogError.rateLimited) { try await useCase.execute(source) }
    }
}
