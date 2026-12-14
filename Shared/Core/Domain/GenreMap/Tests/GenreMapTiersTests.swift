import SharedGenreMapDomain
import Testing

private func classified(
    _ id: String,
    category: String = "rock",
    x: Double = 0,
    y: Double = 0,
    parents: [String] = [],
    neighbors: [String] = [],
    tier: GenreTier = .distant
) -> ClassifiedGenre {
    ClassifiedGenre(
        node: GenreMapNode(id: id, displayName: id, categoryId: category, x: x, y: y, parentIds: parents, neighborIds: neighbors),
        tier: tier
    )
}

struct GenreMapTiersTests {
    @Test func 대분류마다장르가있을때_대분류이름자리를구하면_x와y각각중앙값인지() {
        // given
        let tiers = GenreMapTiers(genres: [
            classified("a", category: "rock", x: 0, y: 1),
            classified("b", category: "jazz", x: -1, y: -1),
            classified("c", category: "rock", x: 0.2, y: -0.5),
            classified("d", category: "rock", x: 1, y: 0),
            classified("e", category: "jazz", x: 0, y: 0.5),
        ], isArchiveEmpty: false)

        // when
        let centers = tiers.categoryCenters

        // then
        #expect(centers == [
            GenreCategoryCenter(categoryID: "rock", x: 0.2, y: 0),
            GenreCategoryCenter(categoryID: "jazz", x: -0.5, y: -0.25),
        ])
    }

    @Test func 내영역과인접과원거리가있을때_연결선을구하면_내영역에서내영역과인접으로만한번씩잇는지() {
        // given
        let tiers = GenreMapTiers(genres: [
            classified("alt-rock", tier: .adjacentUnexplored(connectedMineIDs: ["shoegaze"])),
            classified("shoegaze", parents: ["alt-rock"], neighbors: ["dream-pop", "jazz"], tier: .mine(itemCount: 1)),
            classified("dream-pop", neighbors: ["shoegaze"], tier: .mine(itemCount: 2)),
            classified("noise-pop", neighbors: ["shoegaze"]),
            classified("jazz", neighbors: ["noise-pop"]),
        ], isArchiveEmpty: false)

        // when
        let connections = tiers.connections

        // then
        #expect(connections == [
            GenreConnection(fromID: "shoegaze", toID: "dream-pop"),
            GenreConnection(fromID: "shoegaze", toID: "alt-rock"),
        ])
    }

    @Test func 아는대분류와모르는대분류일때_이름을구하면_정한이름과대문자id인지() {
        // when / then
        #expect(GenreCategoryName.displayName(for: "rnb") == "R&B")
        #expect(GenreCategoryName.displayName(for: "soul-funk") == "SOUL·FUNK")
        #expect(GenreCategoryName.displayName(for: "k-trot") == "K-TROT")
    }
}
