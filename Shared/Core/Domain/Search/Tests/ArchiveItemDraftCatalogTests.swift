import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain
import Testing

struct ArchiveItemDraftCatalogTests {
    @Test func 접미사가붙은싱글앨범을골랐을때_채우면_이름에서접미사를떼고싱글로정하는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        let album = CatalogAlbum(
            id: CatalogID(provider: "itunes", value: "1"), title: "Alison - Single", artist: "Slowdive", trackCount: 2
        )

        // when
        draft.fill(from: album)

        // then
        #expect(draft.title == "Alison")
        #expect(draft.albumTitle == "Alison")
        #expect(draft.releaseType == .single)
    }

    @Test func 곡수가없는앨범을골랐을때_채우면_형태가비어있는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        let album = CatalogAlbum(id: CatalogID(provider: "itunes", value: "1"), title: "Souvlaki", artist: "Slowdive")

        // when
        draft.fill(from: album)

        // then
        #expect(draft.releaseType == nil)
    }

    @Test func 형태를고른기록에서_곡을골라채우면_형태를비우고앨범이름접미사를떼는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.releaseType = .ep
        let track = CatalogTrack(
            id: CatalogID(provider: "itunes", value: "2"), title: "Alison", artist: "Slowdive", albumTitle: "Alison - Single"
        )

        // when
        draft.fill(from: track)

        // then
        #expect(draft.releaseType == nil)
        #expect(draft.albumTitle == "Alison")
    }

    @Test func 앨범이다른같은제목곡일때_검색결과열쇠는_다른기록인지() {
        // given
        let studio = CatalogTrack(id: CatalogID(provider: "spotify", value: "1"), title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")
        let live = CatalogTrack(id: CatalogID(provider: "spotify", value: "2"), title: "Alison", artist: "Slowdive", albumTitle: "Live")

        // when / then
        #expect(ArchiveRecordKey(track: studio) != ArchiveRecordKey(track: live))
    }
}
