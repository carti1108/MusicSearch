import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

struct ArchiveItemTests {
    @Test func 필수값만으로만들면_앨범연결과하이라이트와태그가없는지() {
        // given / when
        let item = ArchiveItem(
            id: ArchiveItemID("a"), kind: .track, title: "t", artist: "a",
            rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )

        // then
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

    @Test func 한세부장르에평점이다른기록이있을때_대표작을찾으면_평점이가장높은기록인지() {
        // given
        let items = [
            makeItem(id: "a1", genreIDs: ["shoegaze"], rating: 4),
            makeItem(id: "a2", genreIDs: ["shoegaze", "dream-pop"], rating: 4.5),
            makeItem(id: "a3", genreIDs: ["dream-pop"], rating: 5),
        ]

        // when
        let representative = items.representative(inGenre: "shoegaze")

        // then
        #expect(representative?.id.rawValue == "a2")
    }

    @Test func 평점이같은기록이있을때_대표작을찾으면_최근에들은기록인지() {
        // given
        let items = [
            makeItem(id: "old", genreIDs: ["shoegaze"], rating: 4, listenDate: utc(2025, 1, 1)),
            makeItem(id: "new", genreIDs: ["shoegaze"], rating: 4, listenDate: utc(2026, 1, 1)),
        ]

        // when
        let representative = items.representative(inGenre: "shoegaze")

        // then
        #expect(representative?.id.rawValue == "new")
    }

    @Test func 장르에기록이없을때_대표작을찾으면_nil인지() {
        // given
        let items = [makeItem(id: "a1", genreIDs: ["dream-pop"])]

        // when
        let representative = items.representative(inGenre: "shoegaze")

        // then
        #expect(representative == nil)
    }
}
