@testable import IOSScreens
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureStatsInterface
import Testing

private func artist(_ name: String, count: Int) -> ArtistStat {
    ArtistStat(key: ArtistName.key(name), displayName: name, count: count, latestItem: makeItem(id: name, artist: name))
}

private func summary(total: Int, _ artists: [ArtistStat]) -> StatsSummary {
    StatsSummary(totalCount: total, artistCount: artists.count, topGenreName: "shoegaze", artists: artists)
}

/// 통계 탭 글자와 비율(ARC-024).
struct StatsDisplayTests {
    @Test func 순위가있을때_1위카드는_곡수와전체기록비율을보이는지() {
        // given
        let stats = summary(total: 8, [artist("Slowdive", count: 3), artist("Ride", count: 1)])

        // when
        let hero = StatsDisplay(summary: stats).hero

        // then
        #expect(hero.rankText == "01")
        #expect(hero.captionText == "3곡 · 전체 기록의 38%")
    }

    @Test func 순위가여럿일때_목록은_2위부터1위대비비율로그리는지() {
        // given
        let stats = summary(total: 8, [artist("Slowdive", count: 4), artist("Ride", count: 2), artist("Lush", count: 1)])

        // when
        let rows = StatsDisplay(summary: stats).rows

        // then
        #expect(rows.map(\.rankText) == ["02", "03"])
        #expect(rows.map(\.countText) == ["2곡", "1곡"])
        #expect(rows.map(\.ratio) == [0.5, 0.25])
    }

    @Test func 아티스트가1명뿐일때_목록은_비어있는지() {
        // when
        let rows = StatsDisplay(summary: summary(total: 2, [artist("Slowdive", count: 2)])).rows

        // then
        #expect(rows.isEmpty)
    }

    @Test func 요약이있을때_요약줄은_총기록과아티스트수와장르를보이는지() {
        // when
        let display = StatsDisplay(summary: summary(total: 12, [artist("Slowdive", count: 3), artist("Ride", count: 1)]))

        // then
        #expect(display.metrics.map(\.value) == ["12곡", "2명", "shoegaze"])
        #expect(display.metrics.map(\.label) == ["남긴 기록", "아티스트", "가장 많은 장르"])
    }

    @Test func 순위가10위를넘을때_순위글자는_두자리그대로인지() {
        // when / then
        #expect(StatsDisplay.rankText(12) == "12")
    }
}
