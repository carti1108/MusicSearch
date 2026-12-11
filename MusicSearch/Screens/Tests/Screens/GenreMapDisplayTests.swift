import CoreGraphics
import MSDesignSystem
@testable import IOSScreens
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain
import Testing

private func genre(_ id: String, x: Double, y: Double) -> ClassifiedGenre {
    ClassifiedGenre(
        node: GenreMapNode(id: id, displayName: id, categoryId: "rock", x: x, y: y, parentIds: [], neighborIds: []),
        tier: .distant
    )
}

/// 장르 맵 글자 위계·평면 좌표·시트 문구(MAP-001).
final class GenreMapDisplayTests {
    @Test func 내영역기록이1건일때_글자는_작은단계인지() {
        #expect(GenreLabelStyle(tier: .mine(itemCount: 1)) == .mineSmall)
    }

    @Test func 내영역기록이2건일때_글자는_중간단계인지() {
        #expect(GenreLabelStyle(tier: .mine(itemCount: 2)) == .mineMedium)
    }

    @Test func 내영역기록이4건일때_글자는_중간단계인지() {
        #expect(GenreLabelStyle(tier: .mine(itemCount: 4)) == .mineMedium)
    }

    @Test func 내영역기록이5건일때_글자는_큰단계인지() {
        #expect(GenreLabelStyle(tier: .mine(itemCount: 5)) == .mineLarge)
    }

    @Test func 내영역단계일때_글자크기는_17과24와42pt인지() {
        #expect([GenreLabelStyle.mineSmall, .mineMedium, .mineLarge].map(\.typography.size) == [17, 24, 42])
    }

    @Test func 인접미개척일때_글자는_인접단계인지() {
        #expect(GenreLabelStyle(tier: .adjacentUnexplored(connectedMineIDs: ["shoegaze"])) == .adjacent)
    }

    @Test func 원거리일때_글자는_원거리단계인지() {
        #expect(GenreLabelStyle(tier: .distant) == .distant)
    }

    @Test func 세장르가한쪽에몰려있을때_펴면_순서를지키며평면양끝까지고르게놓는지() {
        // given
        let genres = [genre("a", x: -0.5, y: 0.9), genre("b", x: 0.9, y: -0.5), genre("c", x: 0.1, y: 0.8)]

        // when
        let positions = GenreMapPlane.spreadPositions(of: genres)

        // then
        let low = GenreMapPlane.edgeMargin
        let high = GenreMapPlane.side - GenreMapPlane.edgeMargin
        #expect(positions["a"] == CGPoint(x: low, y: low))
        #expect(positions["b"] == CGPoint(x: high, y: high))
        #expect(positions["c"] == CGPoint(x: GenreMapPlane.side / 2, y: GenreMapPlane.side / 2))
    }

    @Test func 좌표가같은장르가있을때_펴면_같은자리에놓는지() {
        // given
        let genres = [genre("a", x: 0, y: 0), genre("b", x: 0, y: 0), genre("c", x: 1, y: 1)]

        // when
        let positions = GenreMapPlane.spreadPositions(of: genres)

        // then
        #expect(positions["a"] == positions["b"])
    }

    @Test func 장르가하나일때_펴면_평면가운데인지() {
        // given
        let genres = [genre("a", x: 0.7, y: -0.3)]

        // when
        let positions = GenreMapPlane.spreadPositions(of: genres)

        // then
        #expect(positions["a"] == CGPoint(x: GenreMapPlane.side / 2, y: GenreMapPlane.side / 2))
    }

    @Test func 위계별글자일때_내영역은굵고진하며_인접은원거리보다한단계진한지() {
        // when
        let mine = [GenreLabelStyle.mineSmall, .mineMedium, .mineLarge]
        let unexplored = [GenreLabelStyle.adjacent, .distant]

        // then
        #expect(mine.allSatisfy { $0.typography.weight >= 600 && $0.color == DSColor.textPrimary })
        #expect(unexplored.allSatisfy { $0.typography.weight == 400 })
        #expect(unexplored.map(\.color) == [DSColor.textSecondary, DSColor.textDisabled])
    }

    @Test func 내영역시트일때_설명은_기록건수인지() {
        let sheet = MineGenreSheet(genreID: "dream-pop", displayName: "Dream Pop", itemCount: 4, items: [])
        #expect(sheet.captionText == "기록 4곡")
    }

    @Test func 인접미개척시트일때_설명은_인접미개척인지() {
        let sheet = UnexploredGenreSheet(genreID: "slowcore", displayName: "Slowcore", isAdjacent: true, connectedGenreNames: [])
        #expect(sheet.captionText == "인접 미개척")
    }

    @Test func 원거리시트일때_설명은_원거리인지() {
        let sheet = UnexploredGenreSheet(genreID: "trap", displayName: "Trap", isAdjacent: false, connectedGenreNames: [])
        #expect(sheet.captionText == "원거리")
    }
}
