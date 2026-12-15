import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

private func item(_ id: String, kind: ArchiveKind = .track, genreIDs: [String], intro: Bool = false) -> ArchiveItem {
    ArchiveItem(
        id: ArchiveItemID(id), kind: kind, title: id, artist: "a", genreIDs: genreIDs, rating: 3,
        listenDate: Timestamp(secondsSince1970: 0), checkIDs: intro ? [.intro] : []
    )
}

struct ArchiveListFilterTests {
    let items = [
        item("pop-rock", genreIDs: ["pop", "rock"], intro: true),
        item("pop", genreIDs: ["pop"]),
        item("rock-album", kind: .album, genreIDs: ["rock"], intro: true),
    ]

    @Test func 기본필터일때_적용하면_모든항목이남는지() {
        // when / then
        #expect(ArchiveListFilter().apply(to: items).map(\.id.rawValue) == ["pop-rock", "pop", "rock-album"])
        #expect(ArchiveListFilter().isActive == false)
    }

    @Test func 장르를둘골랐을때_적용하면_두장르를모두가진항목만남는지() {
        // given
        let filter = ArchiveListFilter().togglingGenre("pop").togglingGenre("rock")

        // when
        let result = filter.apply(to: items)

        // then
        #expect(result.map(\.id.rawValue) == ["pop-rock"])
    }

    @Test func 태그를둘골랐을때_적용하면_두태그를대소문자없이모두가진기록만남는지() {
        // given
        let tagged = [
            makeItem(id: "both", tags: ["#새벽", "#Drive"]),
            makeItem(id: "one", tags: ["#새벽"]),
        ]
        let filter = ArchiveListFilter().togglingTag("#새벽").togglingTag("#drive")

        // when
        let result = filter.apply(to: tagged)

        // then
        #expect(result.map(\.id.rawValue) == ["both"])
        #expect(filter.isActive)
    }

    @Test func 고른태그를다시누르면_선택에서빠지는지() {
        // given / when
        let filter = ArchiveListFilter().togglingTag("#새벽").togglingTag("#새벽")

        // then
        #expect(filter.tags.isEmpty)
    }

    @Test func 고른장르를다시누르면_선택에서빠지는지() {
        // given / when
        let filter = ArchiveListFilter().togglingGenre("pop").togglingGenre("pop")

        // then
        #expect(filter.genreIDs.isEmpty)
    }

    @Test func 도입부평가와종류필터를켰을때_적용하면_둘다만족하는항목만남는지() {
        // given
        let filter = ArchiveListFilter(kind: .track, checkIDs: [.intro])

        // when
        let result = filter.apply(to: items)

        // then
        #expect(result.map(\.id.rawValue) == ["pop-rock"])
        #expect(filter.isActive)
    }

    @Test func 앨범종류에서싱글과EP를골랐을때_적용하면_둘중하나인앨범만남는지() {
        // given
        let albums = [
            album("s", type: "single"), album("e", type: "ep"), album("f", type: "full"), album("none", type: nil),
        ]
        let filter = ArchiveListFilter().selectingKind(.album).togglingReleaseType(.single).togglingReleaseType(.ep)

        // when
        let result = filter.apply(to: albums)

        // then
        #expect(result.map(\.id.rawValue) == ["s", "e"])
        #expect(filter.isActive)
    }

    @Test func 형태를고른앨범필터일때_종류를곡으로바꾸면_고른형태를비우는지() {
        // given
        let filter = ArchiveListFilter().selectingKind(.album).togglingReleaseType(.full)

        // when
        let changed = filter.selectingKind(.track)

        // then
        #expect(changed.kind == .track)
        #expect(changed.releaseTypes.isEmpty)
    }

    @Test func 형태를고른앨범필터일때_장르를고르면_고른형태가남는지() {
        // given
        let filter = ArchiveListFilter().selectingKind(.album).togglingReleaseType(.full)

        // when
        let changed = filter.togglingGenre("rock").togglingTag("#새벽")

        // then
        #expect(changed.releaseTypes == [.full])
    }

    @Test func 체크를둘골랐을때_적용하면_둘다켜진기록만남는지() {
        // given
        let checked = [
            makeItem(id: "both", checkIDs: [.intro, .untilEnd]),
            makeItem(id: "one", checkIDs: [.intro]),
        ]
        let filter = ArchiveListFilter().togglingCheck(.intro).togglingCheck(.untilEnd)

        // when
        let result = filter.apply(to: checked)

        // then
        #expect(result.map(\.id.rawValue) == ["both"])
    }

    @Test func 고른체크를다시누르면_선택에서빠지는지() {
        // given / when
        let filter = ArchiveListFilter().togglingCheck(.intro).togglingCheck(.intro)

        // then
        #expect(filter.checkIDs.isEmpty)
        #expect(filter.isActive == false)
    }

    @Test func 지운항목의체크가걸려있을때_목록으로거르면_그체크만빠지는지() {
        // given
        let filter = ArchiveListFilter(genreIDs: ["pop"], checkIDs: [.intro, ChecklistItemID("deleted")])

        // when
        let result = filter.keepingChecks(in: .standard)

        // then
        #expect(result == ArchiveListFilter(genreIDs: ["pop"], checkIDs: [.intro]))
    }

    @Test func 체크를고른필터일때_종류를바꾸면_고른체크가남는지() {
        // given
        let filter = ArchiveListFilter().togglingCheck(.intro)

        // when
        let result = filter.selectingKind(.album).togglingGenre("pop").togglingTag("#새벽").togglingReleaseType(.ep)

        // then
        #expect(result.checkIDs == [.intro])
    }

    private func album(_ id: String, type: String?) -> ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID(id), kind: .album, title: id, artist: "a", rating: 3,
            listenDate: Timestamp(secondsSince1970: 0), albumType: type
        )
    }
}
