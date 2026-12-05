import SharedArchiveTesting
import SharedGenreMapDomain
import Testing

private func node(_ id: String, parents: [String] = [], neighbors: [String] = []) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: parents, neighborIds: neighbors)
}

struct ClassifyGenreMapUseCaseTests {
    let useCase = ClassifyGenreMapUseCaseImpl()

    // shoegaze → neighbors [dream-pop], parents [alt-rock]
    // noise-pop → neighbors [shoegaze] (역방향만 연결)
    let nodes = [
        node("alt-rock"),
        node("shoegaze", parents: ["alt-rock"], neighbors: ["dream-pop"]),
        node("dream-pop"),
        node("noise-pop", neighbors: ["shoegaze"]),
        node("jazz"),
    ]

    @Test func 아카이브가한장르에1건있을때_판정하면_내영역과인접과원거리로나누는지() {
        // given
        let items = [makeItem(id: "1", genreIDs: ["shoegaze"])]

        // when
        let result = useCase.execute(nodes: nodes, items: items)

        // then
        #expect(result.isArchiveEmpty == false)
        #expect(result.genres.map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop", "noise-pop", "jazz"])
        #expect(result.tier(of: "shoegaze") == .mine(itemCount: 1, anchorCount: 0))
        #expect(result.tier(of: "dream-pop") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
        #expect(result.tier(of: "alt-rock") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
        #expect(result.tier(of: "noise-pop") == .distant)
        #expect(result.tier(of: "jazz") == .distant)
    }

    @Test func 여러장르에속한항목과기준점이있을때_판정하면_장르마다건수와기준점수를세는지() {
        // given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"], isAnchor: true),
            makeItem(id: "2", genreIDs: ["shoegaze"]),
            makeItem(id: "3", genreIDs: ["shoegaze"], isAnchor: true),
        ]

        // when
        let result = useCase.execute(nodes: nodes, items: items)

        // then
        #expect(result.tier(of: "shoegaze") == .mine(itemCount: 3, anchorCount: 2))
        #expect(result.tier(of: "dream-pop") == .mine(itemCount: 1, anchorCount: 1))
        #expect(result.tier(of: "alt-rock") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
    }

    @Test func 인접장르가여러내영역과이어져있을때_판정하면_연결된내장르를지도순서로모두담는지() {
        // given
        let nodes = [node("a", neighbors: ["x"]), node("b", parents: ["x"]), node("x")]
        let items = [makeItem(id: "1", genreIDs: ["b"]), makeItem(id: "2", genreIDs: ["a"])]

        // when
        let result = useCase.execute(nodes: nodes, items: items)

        // then
        #expect(result.tier(of: "x") == .adjacentUnexplored(connectedMineIDs: ["a", "b"]))
    }

    @Test func 지도에없는장르ID로판정하면_무시하는지() {
        // when
        let result = useCase.execute(nodes: nodes, items: [makeItem(id: "1", genreIDs: ["Pop"])])

        // then
        #expect(result.isArchiveEmpty == false)
        #expect(result.genres.allSatisfy { $0.tier == .distant })
    }

    @Test func 아카이브0건으로판정하면_전부인접미개척이고isArchiveEmpty인지() {
        // when
        let result = useCase.execute(nodes: nodes, items: [])

        // then
        #expect(result.isArchiveEmpty)
        #expect(result.genres.allSatisfy { $0.tier == .adjacentUnexplored(connectedMineIDs: []) })
    }

    @Test func 한장르에1건으로판정했을때_보기범위를바꾸면_전체는모두내주변만은내영역과인접만보이는지() {
        // given
        let result = useCase.execute(nodes: nodes, items: [makeItem(id: "1", genreIDs: ["shoegaze"])])

        // when / then
        #expect(result.visibleGenres(in: .all).map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop", "noise-pop", "jazz"])
        #expect(result.visibleGenres(in: .nearby).map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop"])
    }

    @Test func 아카이브0건으로판정했을때_내주변만을보면_전부보이는지() {
        // given
        let result = useCase.execute(nodes: nodes, items: [])

        // when / then
        #expect(result.visibleGenres(in: .nearby).count == nodes.count)
    }
}
