import SharedArchiveDomain
import SharedCommonDomain
import Testing

struct ReleaseTypeTests {
    @Test(arguments: [("Alison - Single", 12), ("Dream - EP", 1)])
    func 이름에접미사가있을때_추정하면_곡수보다접미사를따르는지(title: String, trackCount: Int) {
        // given / when
        let type = ReleaseType.estimated(albumTitle: title, trackCount: trackCount)

        // then
        #expect(type == (title.hasSuffix("Single") ? .single : .ep))
    }

    @Test(arguments: [(1, ReleaseType.single), (3, .single), (4, .ep), (6, .ep), (7, .full), (12, .full)])
    func 접미사가없을때_추정하면_곡수로정하는지(trackCount: Int, expected: ReleaseType) {
        // given / when
        let type = ReleaseType.estimated(albumTitle: "Souvlaki", trackCount: trackCount)

        // then
        #expect(type == expected)
    }

    @Test(arguments: [nil, 0] as [Int?])
    func 접미사도곡수도없을때_추정하면_비어있는지(trackCount: Int?) {
        // given / when / then
        #expect(ReleaseType.estimated(albumTitle: "Souvlaki", trackCount: trackCount) == nil)
    }

    @Test func 접미사가붙은이름일때_떼면_앞이름만남는지() {
        // when / then
        #expect(ReleaseType.removingSuffix(from: "Alison - Single") == "Alison")
        #expect(ReleaseType.removingSuffix(from: "Dream - EP") == "Dream")
        #expect(ReleaseType.removingSuffix(from: "Souvlaki") == "Souvlaki")
    }

    @Test(arguments: ["single", "ep", "full"])
    func 저장값이있는앨범일때_읽으면_그형태인지(stored: String) {
        // given
        let item = makeAlbum(albumType: stored)

        // when / then
        #expect(item.releaseType?.rawValue == stored)
    }

    @Test(arguments: ["정규", "album", "single "] as [String])
    func 예전값이든앨범일때_읽으면_비어있는지(stored: String) {
        // given
        let item = makeAlbum(albumType: stored)

        // when / then
        #expect(item.releaseType == nil)
    }

    @Test func 형태값이든곡일때_읽으면_비어있는지() {
        // given
        let item = ArchiveItem(
            id: ArchiveItemID("t"), kind: .track, title: "t", artist: "a", rating: 3,
            listenDate: Timestamp(secondsSince1970: 0), albumType: "single"
        )

        // when / then
        #expect(item.releaseType == nil)
    }

    private func makeAlbum(albumType: String) -> ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID("a"), kind: .album, title: "a", artist: "a", rating: 3,
            listenDate: Timestamp(secondsSince1970: 0), albumType: albumType
        )
    }
}
