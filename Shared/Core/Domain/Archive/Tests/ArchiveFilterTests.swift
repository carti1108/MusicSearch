import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct ArchiveFilterTests {
    let items = [
        makeItem(id: "album", kind: .album),
        makeItem(id: "track", kind: .track),
    ]

    @Test(arguments: [
        (ArchiveFilter.all, ["album", "track"]),
        (ArchiveFilter.album, ["album"]),
        (ArchiveFilter.track, ["track"]),
    ])
    func 종류가섞인항목에필터를적용하면_맞는항목만남는지(filter: ArchiveFilter, expected: [String]) {
        // when / then
        #expect(items.filtered(by: filter).map(\.id.rawValue) == expected)
    }
}
