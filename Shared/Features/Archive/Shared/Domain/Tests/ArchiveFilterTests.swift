import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct ArchiveFilterTests {
    let items = [
        makeItem(id: "album", kind: .album),
        makeItem(id: "anchorAlbum", kind: .album, isAnchor: true),
        makeItem(id: "track", kind: .track),
        makeItem(id: "anchorTrack", kind: .track, isAnchor: true),
    ]

    @Test(arguments: [
        (ArchiveFilter.all, ["album", "anchorAlbum", "track", "anchorTrack"]),
        (ArchiveFilter.album, ["album", "anchorAlbum"]),
        (ArchiveFilter.track, ["track", "anchorTrack"]),
        (ArchiveFilter.anchor, ["anchorAlbum", "anchorTrack"]),
    ])
    func 종류와기준점이섞인항목에필터를적용하면_맞는항목만남는지(filter: ArchiveFilter, expected: [String]) {
        // when / then
        #expect(items.filtered(by: filter).map(\.id.rawValue) == expected)
    }
}
