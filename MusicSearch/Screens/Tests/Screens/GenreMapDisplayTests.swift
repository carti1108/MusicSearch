import CoreGraphics
import MSDesignSystem
@testable import IOSScreens
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain
import Testing
import UIKit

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

    @Test func 서버좌표일때_평면자리를구하면_비율그대로놓고위가플러스y인지() {
        // when
        let topLeft = GenreMapPlane.position(x: -1, y: 1)
        let bottomRight = GenreMapPlane.position(x: 1, y: -1)
        let middle = GenreMapPlane.position(x: 0.5, y: 0)

        // then
        let low = GenreMapPlane.edgeMargin
        let high = GenreMapPlane.side - GenreMapPlane.edgeMargin
        #expect(topLeft == CGPoint(x: low, y: low))
        #expect(bottomRight == CGPoint(x: high, y: high))
        #expect(middle == CGPoint(x: low + (high - low) * 0.75, y: GenreMapPlane.side / 2))
    }

    @Test func 확대배율일때_이름은2배부터점대신보이고대분류이름은1점5배미만에서만보이는지() {
        // when / then
        #expect(GenreMapPlane.showsNames(zoom: 1.99) == false)
        #expect(GenreMapPlane.showsNames(zoom: 2))
        #expect(GenreMapPlane.showsCategoryNames(zoom: 1.49))
        #expect(GenreMapPlane.showsCategoryNames(zoom: 1.5) == false)
    }

    @Test func 위계별점일때_내영역큰단계부터원거리까지작아지는지() {
        // when
        let radii = [GenreLabelStyle.mineLarge, .mineMedium, .mineSmall, .adjacent, .distant].map(\.dotRadius)

        // then
        #expect(radii == radii.sorted(by: >))
        #expect(Set(radii).count == radii.count)
    }

    @Test func 탭한곳근처에장르가있을때_고르면_반경안에서가장가까운장르인지() {
        // given
        let points = [("a", CGPoint(x: 0, y: 0)), ("b", CGPoint(x: 10, y: 0)), ("c", CGPoint(x: 100, y: 100))]

        // when
        let near = GenreMapHitTest.nearest(to: CGPoint(x: 7, y: 0), in: points, radius: 22)
        let far = GenreMapHitTest.nearest(to: CGPoint(x: 50, y: 50), in: points, radius: 22)

        // then
        #expect(near == "b")
        #expect(far == nil)
    }

    @Test func 원거리이름이겹칠때_고르면_먼저온이름과자리잡은글자와겹치지않는것만남기는지() {
        // given
        let occupied = [CGRect(x: 0, y: 0, width: 50, height: 20)]
        let candidates = [
            ("a", CGRect(x: 40, y: 0, width: 50, height: 20)),
            ("b", CGRect(x: 100, y: 0, width: 50, height: 20)),
            ("c", CGRect(x: 120, y: 10, width: 50, height: 20)),
            ("d", CGRect(x: 200, y: 0, width: 50, height: 20)),
        ]

        // when
        let shown = GenreLabelCulling.visible(candidates, avoiding: occupied)

        // then
        #expect(shown == ["b", "d"])
    }

    @Test func 대분류마다장르수가다를때_이름순서를정하면_장르가많은대분류부터이고같으면지도순서인지() {
        // given
        let centers = ["jazz", "rock", "pop"].map { GenreCategoryCenter(categoryID: $0, x: 0, y: 0) }
        let categories = ["jazz", "rock", "rock", "pop", "rock", "pop", "jazz"]

        // when
        let ordered = GenreCategoryOrder.byMemberCount(centers, memberCategoryIDs: categories)

        // then
        #expect(ordered.map(\.categoryID) == ["rock", "jazz", "pop"])
    }

    @Test func 위계가섞여있을때_이름순서를정하면_내영역기록많은순다음인접다음원거리이고같으면지도순서인지() {
        // given
        let genres: [ClassifiedGenre] = [
            ("far", GenreTier.distant), ("near-a", .adjacentUnexplored(connectedMineIDs: ["one"])),
            ("one", .mine(itemCount: 1)), ("five", .mine(itemCount: 5)), ("near-b", .adjacentUnexplored(connectedMineIDs: ["one"])),
        ].map { id, tier in
            ClassifiedGenre(node: GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: []), tier: tier)
        }

        // when
        let ordered = GenreLabelPriority.ordered(genres)

        // then
        #expect(ordered.map(\.node.id) == ["five", "one", "near-a", "near-b", "far"])
    }

    @Test func 위계별번짐일때_내영역이인접보다넓고진하며원거리는번지지않는지() {
        // when
        let mine = GenreMapPalette.halo(for: .mine(itemCount: 1))
        let adjacent = GenreMapPalette.halo(for: .adjacentUnexplored(connectedMineIDs: ["a"]))
        let distant = GenreMapPalette.halo(for: .distant)

        // then
        #expect(distant == nil)
        #expect((mine?.radiusScale ?? 0) > (adjacent?.radiusScale ?? 0))
        #expect((mine?.alpha ?? 0) > (adjacent?.alpha ?? 0))
        #expect((mine?.alpha ?? 1) <= GenreMapPalette.maximumHaloAlpha)
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func 화면모드가정해졌을때_위계별색을풀면_두모드모두글자단계토큰과같은지(style: UIUserInterfaceStyle) {
        // given
        let traits = UITraitCollection(userInterfaceStyle: style)
        let tiers: [GenreTier] = [.mine(itemCount: 5), .adjacentUnexplored(connectedMineIDs: ["a"]), .distant]

        // when
        let colors = tiers.map { GenreMapPalette.color(for: $0).resolvedColor(with: traits) }

        // then
        #expect(colors == tiers.map { GenreLabelStyle(tier: $0).color.uiColor.resolvedColor(with: traits) })
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func 화면모드가정해졌을때_강조색을풀면_탭한연결선과선택과번짐이포인트색인지(style: UIUserInterfaceStyle) {
        // given
        let traits = UITraitCollection(userInterfaceStyle: style)
        let accent = DSColor.accentTint.uiColor.resolvedColor(with: traits)

        // when
        let colors = [GenreMapPalette.highlightedLine, GenreMapPalette.selection, GenreMapPalette.haloColor]
            .map { $0.resolvedColor(with: traits) }

        // then
        #expect(colors.allSatisfy { $0 == accent })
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
        let sheet = UnexploredGenreSheet(genreID: "slowcore", displayName: "Slowcore", connectedGenreNames: [])
        #expect(sheet.captionText == "인접 미개척")
    }

    @Test func 원거리시트일때_설명은_미개척인지() {
        let sheet = DistantGenreSheet(genreID: "jazz", displayName: "Jazz", nearbyGenreNames: [])
        #expect(sheet.captionText == "미개척")
    }

    @Test func 내영역장르가있을때_상태배지는_내장르수와전체수인지() {
        // given
        let node = { (id: String) in GenreMapNode(id: id, displayName: id, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: []) }
        let genres = [
            ClassifiedGenre(node: node("a"), tier: .mine(itemCount: 3)),
            ClassifiedGenre(node: node("b"), tier: .adjacentUnexplored(connectedMineIDs: ["a"])),
            ClassifiedGenre(node: node("c"), tier: .distant),
        ]

        // when
        let text = GenreMapDisplay.statusText(genres: genres)

        // then
        #expect(text == "내 장르 1 / 3")
    }

    @Test func 지도가그려져있을때_다크모드로바뀌면_다시그리는지() {
        // given
        let content = GenreMapContent(genres: [], categoryCenters: [], connections: [], selectedGenreID: nil)

        // when
        let needs = GenreMapCanvas.Coordinator.needsNewScene(
            old: (content, .light), new: (content, .dark)
        )

        // then
        #expect(needs)
    }

    @Test func 내용과모드가같을때_다시그리지않는지() {
        // given
        let content = GenreMapContent(genres: [], categoryCenters: [], connections: [], selectedGenreID: nil)

        // when
        let needs = GenreMapCanvas.Coordinator.needsNewScene(
            old: (content, .dark), new: (content, .dark)
        )

        // then
        #expect(!needs)
    }
}

