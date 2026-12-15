import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0)

struct ArchiveItemDraftTests {
    @Test func 새기록을시작하면_ARC002기본값으로채워지는지() {
        // given / when
        let draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 100))

        // then
        #expect(draft.editingID == nil)
        #expect(draft.kind == .track)
        #expect(draft.rating == 3.0)
        #expect(draft.releaseType == nil)
        #expect(draft.listenDate == Timestamp(secondsSince1970: 100))
        #expect(draft.progression == TrackProgression())
    }

    @Test func 저장된항목을수정하면_ID와플랫폼ID와태그가그대로인지() {
        // given
        let item = ArchiveItem(
            id: ArchiveItemID("a1"), kind: .album, title: "Souvlaki", artist: "Slowdive", genreIDs: ["shoegaze"],
            tags: ["#새벽"], rating: 4.5, memo: "좋음", listenDate: Timestamp(secondsSince1970: 0),
            releaseDate: calendar.startOfDay(CivilDate(year: 1993, month: 6, day: 1)),
            highlightTrackTitles: ["Alison"], platformIDs: ["itunes": "55"]
        )

        // when
        let draft = ArchiveItemDraft(editing: item, calendar: calendar)

        // then
        #expect(draft.editingID == ArchiveItemID("a1"))
        #expect(draft.releaseDate == CivilDate(year: 1993, month: 6, day: 1))
        #expect(draft.item(id: ArchiveItemID("a1"), calendar: calendar) == item)
    }

    @Test(arguments: [("", "Slowdive"), ("Alison", " \n"), ("  ", "")])
    func 제목이나아티스트가공백뿐일때_저장할수없는지(title: String, artist: String) {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.title = title
        draft.artist = artist

        // when / then
        #expect(draft.canSave == false)
    }

    @Test func 제목과아티스트가있을때_저장할수있는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.title = "Alison"
        draft.artist = "Slowdive"

        // when / then
        #expect(draft.canSave)
    }

    @Test func 장르가없고메모도500자를넘을때_검증하면_장르오류를먼저돌려주는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.memo = String(repeating: "가", count: 501)

        // when
        let error = draft.validate()

        // then
        #expect(error == .genreRequired)
    }

    @Test func 장르가있고메모가501자일때_검증하면_메모오류인지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.genreIDs = ["shoegaze"]
        draft.memo = String(repeating: "가", count: 501)

        // when
        let error = draft.validate()

        // then
        #expect(error == .memoTooLong)
    }

    @Test func 장르가있고메모가500자일때_검증하면_통과하는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.genreIDs = ["shoegaze"]
        draft.memo = String(repeating: "가", count: 500)

        // when
        let error = draft.validate()

        // then
        #expect(error == nil)
    }

    @Test(arguments: [(3.3, 3.5), (3.2, 3.0), (-1.0, 0.0), (7.0, 5.0)])
    func 평점을바꾸면_0에서5사이의0점5단위로맞추는지(input: Double, expected: Double) {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))

        // when
        draft.setRating(input)

        // then
        #expect(draft.rating == expected)
    }

    @Test func 메모가비어있을때_항목으로만들면_메모가nil인지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.memo = ""

        // when
        let item = draft.item(id: ArchiveItemID("n1"), calendar: calendar)

        // then
        #expect(item.memo == nil)
    }

    @Test func 형태가저장된앨범을수정할때_항목으로만들면_형태를저장값으로되돌리는지() {
        // given
        let album = ArchiveItem(
            id: ArchiveItemID("a1"), kind: .album, title: "Dream", artist: "a", rating: 3,
            listenDate: Timestamp(secondsSince1970: 0), albumType: "ep"
        )
        var draft = ArchiveItemDraft(editing: album, calendar: calendar)

        // when
        draft.releaseType = .single
        let item = draft.item(id: album.id, calendar: calendar)

        // then
        #expect(item.albumType == "single")
        #expect(item.releaseType == .single)
    }

    @Test func 형태를고른곡기록일때_항목으로만들면_형태를저장하지않는지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(secondsSince1970: 0))
        draft.releaseType = .full

        // when
        let item = draft.item(id: ArchiveItemID("t1"), calendar: calendar)

        // then
        #expect(item.albumType == nil)
    }
}
