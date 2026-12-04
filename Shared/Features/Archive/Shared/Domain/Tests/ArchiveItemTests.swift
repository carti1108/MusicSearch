import SharedArchiveDomain
import SharedArchiveTesting
import SharedDomain
import Testing

@Suite("ArchiveItem")
struct ArchiveItemTests {
    @Test("새 필드의 기본값: 기준점 아님, 앨범 연결·하이라이트·태그 없음")
    func defaults() {
        // Given / When
        let item = ArchiveItem(
            id: ArchiveItemID("a"), kind: .track, title: "t", artist: "a",
            rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )

        // Then
        #expect(item.isAnchor == false)
        #expect(item.albumID == nil)
        #expect(item.highlightTrackTitles.isEmpty)
        #expect(item.tags.isEmpty)
        #expect(item.progression == TrackProgression())
    }

    @Test("기존 ArchivedTrack 필드를 모두 담는다")
    func holdsLegacyFields() {
        // Given / When
        let item = ArchiveItem(
            id: ArchiveItemID("legacy"), kind: .track, title: "Song", artist: "Artist",
            genreIDs: ["pop"], rating: 4.5, memo: "memo",
            listenDate: Timestamp(secondsSince1970: 100), releaseDate: Timestamp(secondsSince1970: 50),
            platformIDs: ["spotify": "abc"], coverImage: [0xFF, 0xD8], label: "Label",
            albumTitle: "Album", distributor: "Dist", albumType: "정규",
            progression: TrackProgression(isIntroGood: true, isGoodUntilMiddle: true, isGoodUntilEnd: false)
        )

        // Then
        #expect(item.platformIDs == ["spotify": "abc"])
        #expect(item.coverImage == [0xFF, 0xD8])
        #expect(item.label == "Label")
        #expect(item.albumTitle == "Album")
        #expect(item.distributor == "Dist")
        #expect(item.albumType == "정규")
        #expect(item.releaseDate == Timestamp(secondsSince1970: 50))
        #expect(item.progression.isIntroGood && item.progression.isGoodUntilMiddle && !item.progression.isGoodUntilEnd)
    }

    @Test("앨범에 연결된 곡만 돌려준다")
    func tracksLinkedToAlbum() {
        // Given
        let album = makeItem(id: "album", kind: .album, highlightTrackTitles: ["B-side"])
        let linked1 = makeItem(id: "t1", albumID: album.id)
        let linked2 = makeItem(id: "t2", albumID: album.id)
        let standalone = makeItem(id: "t3")
        let otherAlbumTrack = makeItem(id: "t4", albumID: ArchiveItemID("other"))
        let items = [album, linked1, standalone, linked2, otherAlbumTrack]

        // When
        let tracks = items.tracks(linkedTo: album)

        // Then
        #expect(tracks.map(\.id) == [linked1.id, linked2.id])
        #expect(album.highlightTrackTitles == ["B-side"])
    }

    @Test("한 세부장르에 기준점을 여러 개 둘 수 있다")
    func multipleAnchorsPerGenre() {
        // Given
        let items = [
            makeItem(id: "a1", kind: .album, genreIDs: ["shoegaze"], isAnchor: true),
            makeItem(id: "a2", genreIDs: ["shoegaze", "dream-pop"], isAnchor: true),
            makeItem(id: "a3", genreIDs: ["shoegaze"]),
            makeItem(id: "a4", genreIDs: ["dream-pop"], isAnchor: true),
        ]

        // When
        let anchors = items.anchors(inGenre: "shoegaze")

        // Then
        #expect(anchors.map(\.id.rawValue) == ["a1", "a2"])
    }
}
