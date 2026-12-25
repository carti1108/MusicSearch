import SharedSearchDomain
import SharedSearchTesting
import Testing

private let slowdive = CatalogID(provider: "itunes", value: "528315")

private func album(_ id: String, _ title: String, _ artist: String = "Slowdive") -> CatalogAlbum {
    CatalogAlbum(id: CatalogID(provider: "itunes", value: id), title: title, artist: artist, artistID: slowdive)
}

private func track(_ title: String, _ artist: String, albumID: String?, album: String?) -> CatalogTrack {
    CatalogTrack(
        id: CatalogID(provider: "itunes", value: "t-\(title)-\(albumID ?? "")"), title: title, artist: artist, artistID: slowdive,
        albumID: albumID.map { CatalogID(provider: "itunes", value: $0) }, albumTitle: album, artworkURL: "https://a/\(albumID ?? "").jpg"
    )
}

/// 노래 검색 결과로 만든 발매.
private func releaseFromTrack(_ id: String, _ title: String) -> CatalogAlbum {
    CatalogAlbum(
        id: CatalogID(provider: "itunes", value: id), title: title, artist: "Slowdive", artistID: slowdive, artworkURL: "https://a/\(id).jpg"
    )
}

/// 기록에 맞는 외부 발매 찾기(DIG-006).
@MainActor
struct FindReleaseUseCaseTests {
    @Test func 아티스트와앨범이름이같은발매가하나일때_찾으면_그발매로확정하는지() async throws {
        // given
        let catalog = FakeMusicCatalog(albums: .success([
            album("1", "Souvlaki (Live)"), album("2", "Souvlaki", "Cover Band"), album("3", "Souvlaki"),
        ]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")

        // then
        #expect(match == .confirmed(album("3", "Souvlaki")))
    }

    @Test func 대소문자와공백만다른발매일때_찾으면_같은발매로확정하는지() async throws {
        // given
        let catalog = FakeMusicCatalog(albums: .success([album("1", "just  for A day", "SLOW DIVE")]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Catch the Breeze", artist: "Slowdive", albumTitle: "Just for a Day")

        // then
        #expect(match == .confirmed(album("1", "just  for A day", "SLOW DIVE")))
    }

    @Test(arguments: ["Morningrise - EP", "Morningrise - Single"])
    func 발매이름끝에형태표기가붙었을때_찾으면_떼고비교하는지(releaseTitle: String) async throws {
        // given
        let catalog = FakeMusicCatalog(albums: .success([album("1", releaseTitle)]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Morningrise", artist: "Slowdive", albumTitle: "Morningrise")

        // then
        #expect(match == .confirmed(album("1", releaseTitle)))
    }

    @Test func 기록의아티스트가쉼표로여러명일때_찾으면_첫아티스트로검색하고맞추는지() async throws {
        // given
        let release = album("1", "Random Access Memories", "Daft Punk")
        let catalog = FakeMusicCatalog(albums: .success([release]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Get Lucky", artist: "Daft Punk, Pharrell Williams", albumTitle: "Random Access Memories")

        // then
        #expect(catalog.queries == ["Random Access Memories Daft Punk"])
        #expect(match == .confirmed(release))
    }

    @Test func 아티스트와앨범이름이같은발매가여러개일때_찾으면_그발매들만후보인지() async throws {
        // given
        let catalog = FakeMusicCatalog(albums: .success([
            album("1", "Souvlaki"), album("2", "Souvlaki (Live)"), album("3", "Souvlaki"),
        ]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")

        // then
        #expect(match == .candidates([album("1", "Souvlaki"), album("3", "Souvlaki")]))
    }

    @Test func 앨범검색에같은발매가없을때_찾으면_제목으로다시찾아확정하는지() async throws {
        // given
        let catalog = FakeMusicCatalog(
            tracks: .success([
                track("Alison", "Slowdive", albumID: "1", album: "Souvlaki"),
                track("Alison", "Slowdive", albumID: "2", album: "Upside Down"),
            ]),
            albums: .success([])
        )

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")

        // then
        #expect(catalog.queries == ["Souvlaki Slowdive", "Alison Slowdive"])
        #expect(match == .confirmed(releaseFromTrack("1", "Souvlaki")))
    }

    @Test func 앨범이름이같은발매가없을때_찾으면_같은아티스트의발매를겹치지않게후보로주는지() async throws {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([
            track("Alison", "Slowdive", albumID: "1", album: "Souvlaki"),
            track("Alison (Live)", "Slowdive", albumID: "1", album: "Souvlaki"),
            track("Alison", "Future 3", albumID: "2", album: "Blue Skied"),
            track("Alison", "Slowdive", albumID: nil, album: nil),
            track("Alison", "Slowdive", albumID: "3", album: "Upside Down"),
        ]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki (Remastered)")

        // then
        #expect(match == .candidates([releaseFromTrack("1", "Souvlaki"), releaseFromTrack("3", "Upside Down")]))
    }

    @Test(arguments: [nil, "", "  "])
    func 기록에앨범이름이없을때_찾으면_제목으로만찾고하나여도후보로주는지(albumTitle: String?) async throws {
        // given
        let catalog = FakeMusicCatalog(tracks: .success([track("Alison", "Slowdive", albumID: "1", album: "Souvlaki")]))

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: albumTitle)

        // then
        #expect(catalog.queries == ["Alison Slowdive"])
        #expect(match == .candidates([releaseFromTrack("1", "Souvlaki")]))
    }

    @Test func 같은아티스트의발매가없을때_찾으면_오류없이없음인지() async throws {
        // given
        let catalog = FakeMusicCatalog(
            tracks: .success([track("Alison", "Future 3", albumID: "2", album: "Blue Skied")]),
            albums: .success([album("2", "Souvlaki", "Cover Band")])
        )

        // when
        let match = try await FindReleaseUseCaseImpl(catalog: catalog)
            .execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")

        // then
        #expect(match == .notFound)
    }

    @Test(arguments: [MusicCatalogError.unavailable, .rateLimited])
    func 앨범검색이실패할때_찾으면_없음으로바꾸지않고오류를던지는지(failure: MusicCatalogError) async {
        // given
        let catalog = FakeMusicCatalog(albums: .failure(failure))

        // when / then
        await #expect(throws: failure) {
            try await FindReleaseUseCaseImpl(catalog: catalog).execute(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")
        }
    }
}
