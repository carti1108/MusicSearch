import SharedArchiveDomain
import SharedArchiveTesting
import Testing

@Suite("ArchiveFilter")
struct ArchiveFilterTests {
    let items = [
        makeItem(id: "album", kind: .album),
        makeItem(id: "anchorAlbum", kind: .album, isAnchor: true),
        makeItem(id: "track", kind: .track),
        makeItem(id: "anchorTrack", kind: .track, isAnchor: true),
    ]

    @Test("필터별 결과", arguments: [
        (ArchiveFilter.all, ["album", "anchorAlbum", "track", "anchorTrack"]),
        (ArchiveFilter.album, ["album", "anchorAlbum"]),
        (ArchiveFilter.track, ["track", "anchorTrack"]),
        (ArchiveFilter.anchor, ["anchorAlbum", "anchorTrack"]),
    ])
    func filter(filter: ArchiveFilter, expected: [String]) {
        #expect(items.filtered(by: filter).map(\.id.rawValue) == expected)
    }
}
