import Testing
@testable import MSDesignSystem

@Suite struct DSRankTests {
    @Test func podiumFirstIsLargeAndPrimary() {
        let style = DSRankBadgeStyle(rank: 1, kind: .podium)
        #expect(style.typography == DSTypography.rankLg)
        #expect(style.color == DSColor.textPrimary)
    }

    @Test func podiumOthersAreMediumAndSecondary() {
        #expect(DSRankBadgeStyle(rank: 3, kind: .podium) == DSRankBadgeStyle(typography: DSTypography.rankMd, color: DSColor.textSecondary))
    }

    @Test func listUsesTitle() {
        #expect(DSRankBadgeStyle(rank: 4, kind: .list).typography == DSTypography.titleMd)
    }

    @Test func rankLabel() {
        #expect(DSRankBadge.accessibilityLabel(rank: 4) == "4위")
    }

    @Test(arguments: [(3, DSTrend.up(3)), (-2, .down(2)), (0, .flat)])
    func trendFromDelta(_ delta: Int, _ expected: DSTrend) {
        #expect(DSTrend(delta: delta) == expected)
    }

    @Test func trendTexts() {
        #expect(DSTrend.up(3).symbolText == "▲ 3")
        #expect(DSTrend.down(2).accessibilityText == "2계단 하락")
        #expect(DSTrend.flat.symbolText == "–")
        #expect(DSTrend.flat.accessibilityText == "변동 없음")
    }
}
