import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedGenreMapDomain
import Testing

private func node(_ id: String) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: [])
}

private func snapshot(_ items: [ArchiveItem]) -> GenreMapSnapshot {
    let nodes = [node("shoegaze"), node("dream-pop"), node("jazz")]
    return GenreMapSnapshot(tiers: ClassifyGenreMapUseCaseImpl().execute(nodes: nodes, items: items), items: items)
}

private func day(_ value: Double) -> Timestamp {
    Timestamp(secondsSince1970: value * 86_400)
}

/// 지도를 처음 열 때 맞출 세부장르(MAP-001).
struct GenreMapSnapshotTests {
    @Test func 내영역건수가다를때_처음장르는_기록이가장많은장르인지() {
        // given
        let result = snapshot([
            makeItem(id: "1", genreIDs: ["shoegaze"]),
            makeItem(id: "2", genreIDs: ["dream-pop"]),
            makeItem(id: "3", genreIDs: ["dream-pop"]),
        ])

        // when
        let focus = result.focusGenreID

        // then
        #expect(focus == "dream-pop")
    }

    @Test func 내영역건수가같을때_처음장르는_가장최근에들은장르인지() {
        // given
        let result = snapshot([
            makeItem(id: "1", genreIDs: ["dream-pop"], listenDate: day(1)),
            makeItem(id: "2", genreIDs: ["shoegaze"], listenDate: day(3)),
            makeItem(id: "3", genreIDs: ["dream-pop"], listenDate: day(2)),
            makeItem(id: "4", genreIDs: ["shoegaze"], listenDate: day(0)),
        ])

        // when
        let focus = result.focusGenreID

        // then
        #expect(focus == "shoegaze")
    }

    @Test func 아카이브가0건일때_처음장르는_없는지() {
        // given
        let result = snapshot([])

        // when
        let focus = result.focusGenreID

        // then
        #expect(focus == nil)
    }
}
