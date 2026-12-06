import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

struct ArchiveItemTests {
    @Test func 필수값만으로만들면_기준점이아니고앨범연결과하이라이트와태그가없는지() {
        // given / when
        let item = ArchiveItem(
            id: ArchiveItemID("a"), kind: .track, title: "t", artist: "a",
            rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )

        // then
        #expect(item.isAnchor == false)
        #expect(item.albumID == nil)
        #expect(item.highlightTrackTitles.isEmpty)
        #expect(item.tags.isEmpty)
        #expect(item.progression == TrackProgression())
    }

    @Test func 기존ArchivedTrack필드로만들면_모두담는지() {
        // given / when
        let item = ArchiveItem(
            id: ArchiveItemID("legacy"), kind: .track, title: "Song", artist: "Artist",
            genreIDs: ["pop"], rating: 4.5, memo: "memo",
            listenDate: Timestamp(secondsSince1970: 100), releaseDate: Timestamp(secondsSince1970: 50),
            platformIDs: ["spotify": "abc"], coverImage: [0xFF, 0xD8], label: "Label",
            albumTitle: "Album", distributor: "Dist", albumType: "정규",
            progression: TrackProgression(isIntroGood: true, isGoodUntilMiddle: true, isGoodUntilEnd: false)
        )

        // then
        #expect(item.platformIDs == ["spotify": "abc"])
        #expect(item.coverImage == [0xFF, 0xD8])
        #expect(item.label == "Label")
        #expect(item.albumTitle == "Album")
        #expect(item.distributor == "Dist")
        #expect(item.albumType == "정규")
        #expect(item.releaseDate == Timestamp(secondsSince1970: 50))
        #expect(item.progression.isIntroGood && item.progression.isGoodUntilMiddle && !item.progression.isGoodUntilEnd)
    }

    @Test func 앨범에연결된곡과아닌곡이섞여있을때_앨범의곡을찾으면_연결된곡만돌려주는지() {
        // given
        let album = makeItem(id: "album", kind: .album, highlightTrackTitles: ["B-side"])
        let linked1 = makeItem(id: "t1", albumID: album.id)
        let linked2 = makeItem(id: "t2", albumID: album.id)
        let standalone = makeItem(id: "t3")
        let otherAlbumTrack = makeItem(id: "t4", albumID: ArchiveItemID("other"))
        let items = [album, linked1, standalone, linked2, otherAlbumTrack]

        // when
        let tracks = items.tracks(linkedTo: album)

        // then
        #expect(tracks.map(\.id) == [linked1.id, linked2.id])
        #expect(album.highlightTrackTitles == ["B-side"])
    }

    @Test func 한세부장르에기준점이여러개있을때_장르의기준점을찾으면_모두돌려주는지() {
        // given
        let items = [
            makeItem(id: "a1", kind: .album, genreIDs: ["shoegaze"], isAnchor: true),
            makeItem(id: "a2", genreIDs: ["shoegaze", "dream-pop"], isAnchor: true),
            makeItem(id: "a3", genreIDs: ["shoegaze"]),
            makeItem(id: "a4", genreIDs: ["dream-pop"], isAnchor: true),
        ]

        // when
        let anchors = items.anchors(inGenre: "shoegaze")

        // then
        #expect(anchors.map(\.id.rawValue) == ["a1", "a2"])
    }
}
