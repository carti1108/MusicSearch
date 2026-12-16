import SharedSearchDomain
import SharedSearchTesting
import Testing

private func track(_ title: String, _ artist: String, preview: String?) -> CatalogTrack {
    CatalogTrack(id: CatalogID(provider: "itunes", value: title), title: title, artist: artist, previewURL: preview)
}

/// 제목·아티스트로 iTunes 30초 미리듣기 주소 찾기(COM-009-H).
@MainActor
struct FindPreviewURLUseCaseTests {
    @Test func 제목과아티스트가같은곡이있을때_찾으면_그곡의미리듣기주소인지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([
            track("Alison (Remastered)", "Slowdive", preview: "https://p/remaster.m4a"),
            track("alison", "SLOWDIVE", preview: "https://p/alison.m4a"),
        ]))

        // when
        let url = await FindPreviewURLUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(url == "https://p/alison.m4a")
    }

    @Test func 찾으면_제목과아티스트로한번만검색하는지() async {
        // given
        let catalog = FakeMusicCatalog()

        // when
        _ = await FindPreviewURLUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(catalog.queries == ["Alison Slowdive"])
    }

    @Test func 같은곡이없을때_찾으면_주소가없는지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([track("Machine Gun", "Slowdive", preview: "https://p/mg.m4a")]))

        // when
        let url = await FindPreviewURLUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(url == nil)
    }

    @Test func 같은곡에미리듣기주소가없을때_찾으면_주소가없는지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([track("Alison", "Slowdive", preview: nil)]))

        // when
        let url = await FindPreviewURLUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(url == nil)
    }

    @Test func 검색이실패할때_찾으면_주소가없는지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .failure(.unavailable))

        // when
        let url = await FindPreviewURLUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive")

        // then
        #expect(url == nil)
    }

    @Test func 아티스트가쉼표로여러명일때_찾으면_첫아티스트로검색하고맞추는지() async {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([
            track("Get Lucky", "Pharrell Williams", preview: "https://p/other.m4a"),
            track("Get Lucky", "Daft Punk", preview: "https://p/lucky.m4a"),
        ]))

        // when
        let url = await FindPreviewURLUseCaseImpl(catalog: catalog)
            .execute(title: "Get Lucky", artist: "Daft Punk, Pharrell Williams, Nile Rodgers")

        // then
        #expect(catalog.queries == ["Get Lucky Daft Punk"])
        #expect(url == "https://p/lucky.m4a")
    }
}
