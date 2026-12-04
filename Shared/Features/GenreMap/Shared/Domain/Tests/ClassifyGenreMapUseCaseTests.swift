import SharedArchiveTesting
import SharedGenreMapDomain
import Testing

private func node(_ id: String, parents: [String] = [], neighbors: [String] = []) -> GenreMapNode {
    GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: parents, neighborIds: neighbors)
}

@Suite("ClassifyGenreMapUseCase")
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

    @Test("아카이브 1건이면 내 영역, 내 영역의 neighborIds·parentIds에 든 0건 장르는 인접, 나머지는 원거리")
    func tierBoundaries() {
        // Given
        let items = [makeItem(id: "1", genreIDs: ["shoegaze"])]

        // When
        let result = useCase.execute(nodes: nodes, items: items)

        // Then
        #expect(result.isArchiveEmpty == false)
        #expect(result.genres.map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop", "noise-pop", "jazz"])
        #expect(result.tier(of: "shoegaze") == .mine(itemCount: 1, anchorCount: 0))
        #expect(result.tier(of: "dream-pop") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
        #expect(result.tier(of: "alt-rock") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
        #expect(result.tier(of: "noise-pop") == .distant)
        #expect(result.tier(of: "jazz") == .distant)
    }

    @Test("건수와 기준점 수를 세고, 여러 장르에 속한 항목은 각 장르에 1건씩 센다")
    func countsItemsAndAnchors() {
        // Given
        let items = [
            makeItem(id: "1", genreIDs: ["shoegaze", "dream-pop"], isAnchor: true),
            makeItem(id: "2", genreIDs: ["shoegaze"]),
            makeItem(id: "3", genreIDs: ["shoegaze"], isAnchor: true),
        ]

        // When
        let result = useCase.execute(nodes: nodes, items: items)

        // Then
        #expect(result.tier(of: "shoegaze") == .mine(itemCount: 3, anchorCount: 2))
        #expect(result.tier(of: "dream-pop") == .mine(itemCount: 1, anchorCount: 1))
        #expect(result.tier(of: "alt-rock") == .adjacentUnexplored(connectedMineIDs: ["shoegaze"]))
    }

    @Test("여러 내 영역과 이어진 인접 장르는 연결된 내 장르를 지도 순서로 모두 담는다")
    func adjacentListsAllConnectedMineGenres() {
        // Given
        let nodes = [node("a", neighbors: ["x"]), node("b", parents: ["x"]), node("x")]
        let items = [makeItem(id: "1", genreIDs: ["b"]), makeItem(id: "2", genreIDs: ["a"])]

        // When
        let result = useCase.execute(nodes: nodes, items: items)

        // Then
        #expect(result.tier(of: "x") == .adjacentUnexplored(connectedMineIDs: ["a", "b"]))
    }

    @Test("지도에 없는 장르 ID는 무시한다")
    func ignoresGenresNotOnMap() {
        let result = useCase.execute(nodes: nodes, items: [makeItem(id: "1", genreIDs: ["Pop"])])
        #expect(result.isArchiveEmpty == false)
        #expect(result.genres.allSatisfy { $0.tier == .distant })
    }

    @Test("아카이브 0건이면 전부 인접 미개척이고 isArchiveEmpty다")
    func emptyArchiveMarksAllUnexplored() {
        // When
        let result = useCase.execute(nodes: nodes, items: [])

        // Then
        #expect(result.isArchiveEmpty)
        #expect(result.genres.allSatisfy { $0.tier == .adjacentUnexplored(connectedMineIDs: []) })
    }

    @Test("보기 범위: 전체 맵은 모두, 내 주변만은 내 영역과 인접만 지도 순서대로")
    func scopes() {
        // Given
        let result = useCase.execute(nodes: nodes, items: [makeItem(id: "1", genreIDs: ["shoegaze"])])

        // When / Then
        #expect(result.visibleGenres(in: .all).map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop", "noise-pop", "jazz"])
        #expect(result.visibleGenres(in: .nearby).map(\.node.id) == ["alt-rock", "shoegaze", "dream-pop"])
    }

    @Test("아카이브 0건이면 내 주변만에도 전부 보인다")
    func nearbyWithEmptyArchiveShowsAll() {
        let result = useCase.execute(nodes: nodes, items: [])
        #expect(result.visibleGenres(in: .nearby).count == nodes.count)
    }
}
