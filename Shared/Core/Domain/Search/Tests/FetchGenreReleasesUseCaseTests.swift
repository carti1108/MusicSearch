import SharedSearchDomain
import SharedSearchTesting
import Testing

private func id(_ value: String) -> CatalogID { CatalogID(provider: "itunes", value: value) }

private func album(_ value: String) -> CatalogAlbum {
    CatalogAlbum(id: id(value), title: "Album \(value)", artist: "Slowdive", artistID: id("528315"))
}

private func track(_ value: String, albumID: String) -> CatalogTrack {
    CatalogTrack(
        id: id("t\(value)"), title: "Track \(value)", artist: "Slowdive", artistID: id("528315"),
        albumID: id(albumID), albumTitle: "Album \(albumID)"
    )
}

/// 세부장르의 발매 조회(MAP-002-B).
@MainActor
struct FetchGenreReleasesUseCaseTests {
    @Test func 발매가20건일때_장르로찾으면_곡은찾지않고그대로돌려주는지() async throws {
        // given
        let albums = (1...20).map { album("\($0)") }
        let catalog = FakeGenreReleaseCatalog(albums: .success(albums))

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "shoegaze")

        // then
        #expect(releases == albums)
        #expect(catalog.albumGenreNames == ["shoegaze"])
        #expect(catalog.trackGenreNames.isEmpty)
    }

    @Test func 발매가19건일때_장르로찾으면_곡이실린발매를겹치지않게뒤에붙이는지() async throws {
        // given
        let albums = (1...19).map { album("\($0)") }
        let catalog = FakeGenreReleaseCatalog(
            albums: .success(albums),
            tracks: .success([track("1", albumID: "19"), track("2", albumID: "30"), track("3", albumID: "30")])
        )

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "holy minimalism")

        // then
        #expect(releases == albums + [album("30")])
        #expect(catalog.trackGenreNames == ["holy minimalism"])
    }

    /// 커버 화면은 ID가 겹치면 종료되므로 앨범 검색 결과 안에서도 거른다.
    @Test func 앨범검색결과에같은발매가겹칠때_장르로찾으면_처음것만남기고모자란만큼곡으로채우는지() async throws {
        // given
        let albums = (1...19).map { album("\($0)") }
        let catalog = FakeGenreReleaseCatalog(
            albums: .success(albums + [album("1")]), tracks: .success([track("1", albumID: "30")])
        )

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "zemirot")

        // then
        #expect(releases == albums + [album("30")])
    }

    @Test func 앨범검색결과가겹치고곡검색이실패할때_장르로찾으면_겹치지않은발매만돌려주는지() async throws {
        // given
        let catalog = FakeGenreReleaseCatalog(
            albums: .success([album("1"), album("2"), album("1")]), tracks: .failure(.rateLimited)
        )

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "zemirot")

        // then
        #expect(releases == [album("1"), album("2")])
    }

    @Test func 발매와곡이모두0건일때_장르로찾으면_빈목록을돌려주는지() async throws {
        // given
        let catalog = FakeGenreReleaseCatalog()

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "batonebi songs")

        // then
        #expect(releases.isEmpty)
    }

    @Test func 발매가적고곡검색이실패할때_장르로찾으면_찾은발매만돌려주는지() async throws {
        // given
        let catalog = FakeGenreReleaseCatalog(albums: .success([album("1")]), tracks: .failure(.rateLimited))

        // when
        let releases = try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "zemirot")

        // then
        #expect(releases == [album("1")])
    }

    @Test func 발매가0건이고곡검색이실패할때_장르로찾으면_오류를던지는지() async {
        // given
        let catalog = FakeGenreReleaseCatalog(tracks: .failure(.rateLimited))

        // when / then
        await #expect(throws: MusicCatalogError.rateLimited) {
            try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "zemirot")
        }
    }

    @Test func 발매검색이실패할때_장르로찾으면_곡을찾지않고오류를던지는지() async {
        // given
        let catalog = FakeGenreReleaseCatalog(albums: .failure(.unavailable))

        // when / then
        await #expect(throws: MusicCatalogError.unavailable) {
            try await FetchGenreReleasesUseCaseImpl(catalog: catalog).execute(genreName: "zemirot")
        }
        #expect(catalog.trackGenreNames.isEmpty)
    }
}
