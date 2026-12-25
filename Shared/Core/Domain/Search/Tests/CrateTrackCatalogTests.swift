import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain
import Testing

private func id(_ value: String) -> CatalogID { CatalogID(provider: "itunes", value: value) }

private let pygmalion = CatalogAlbum(
    id: id("66"), title: "Pygmalion", artist: "Slowdive", artistID: id("528315"),
    artworkURL: "https://a/66.jpg", releaseDate: CivilDate(year: 1995, month: 2, day: 6)
)

/// 카탈로그 곡을 크레이트에 담을 값으로 바꾼다(DIG-004, DIG-006-E).
struct CrateTrackCatalogTests {
    @Test func 앨범정보가없는수록곡일때_담을값으로바꾸면_펼친발매의정보와연결을채우는지() {
        // given
        let track = CatalogTrack(id: id("201"), title: "Rutti", artist: "Slowdive")

        // when
        let crateTrack = CrateTrack(track: track, release: pygmalion)

        // then
        #expect(crateTrack == CrateTrack(
            title: "Rutti", artist: "Slowdive", albumTitle: "Pygmalion", artworkURL: "https://a/66.jpg",
            releaseDate: CivilDate(year: 1995, month: 2, day: 6),
            platformIDs: ["itunes": "201", "itunes.release": "66", "itunes.artist": "528315"]
        ))
    }

    @Test func 발매없이찾은곡일때_담을값으로바꾸면_곡이실린발매로연결하는지() {
        // given
        let track = CatalogTrack(
            id: id("301"), title: "Funky Drummer", artist: "James Brown", artistID: id("117118"),
            albumID: id("77"), albumTitle: "In the Jungle Groove"
        )

        // when
        let crateTrack = CrateTrack(track: track)

        // then
        #expect(crateTrack.albumTitle == "In the Jungle Groove")
        #expect(ReleaseLink(platformIDs: crateTrack.platformIDs) == ReleaseLink(provider: "itunes", releaseID: "77", artistID: "117118"))
    }

    @Test func 모음집의수록곡일때_담을값으로바꾸면_곡을부른아티스트로연결하는지() {
        // given
        let compilation = CatalogAlbum(
            id: id("880445275"), title: "Pacific Reggae, Vol. 1", artist: "Various Artists", artistID: id("36270")
        )
        let track = CatalogTrack(id: id("401"), title: "Kanikapila", artist: "Three Houses Down", artistID: id("296293434"))

        // when
        let crateTrack = CrateTrack(track: track, release: compilation)

        // then
        #expect(ReleaseLink(platformIDs: crateTrack.platformIDs)
            == ReleaseLink(provider: "itunes", releaseID: "880445275", artistID: "296293434"))
    }

    @Test func 아티스트를모르는발매일때_연결을만들면_없는지() {
        // given
        let compilation = CatalogAlbum(id: id("88"), title: "Trainspotting", artist: "Various Artists")

        // when / then
        #expect(ReleaseLink(album: compilation) == nil)
    }
}
