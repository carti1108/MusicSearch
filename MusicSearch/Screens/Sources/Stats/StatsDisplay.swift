import SharedArchiveDomain
import SharedFeatureStatsInterface

/// 통계 탭 글자와 비율(ARC-024). 화면은 이 값을 그리기만 한다.
struct StatsDisplay {
    static let title = "통계"
    static let sectionTitle = "많이 들은 아티스트"
    static let listTitle = "전체 순위"
    static let showRecordsTitle = "이 아티스트 기록 보기"
    static let emptyTitle = "아직 쌓인 통계가 없어요"
    static let emptyMessage = "아카이브에 곡이나 앨범을 기록하면 많이 들은 아티스트와 장르 통계가 여기 모여요."
    static let goToArchiveTitle = "아카이브로 이동"

    struct Metric: Equatable {
        let label: String
        let value: String
    }

    struct Hero: Equatable {
        let artist: ArtistStat
        let rankText: String
        let captionText: String
    }

    struct Row: Equatable, Identifiable {
        let artist: ArtistStat
        let rankText: String
        let countText: String
        /// 1위 기록 수 대비 비율(0~1).
        let ratio: Double

        var id: String { artist.key }
    }

    let metrics: [Metric]
    let hero: Hero
    /// 2위부터. 1명뿐이면 비어 있다.
    let rows: [Row]

    /// `summary.artists`는 비어 있지 않다(`StatsViewState.ranked`).
    init(summary: StatsSummary) {
        metrics = [
            Metric(label: "남긴 기록", value: Self.countText(summary.totalCount)),
            Metric(label: "아티스트", value: "\(summary.artistCount)명"),
            Metric(label: "가장 많은 장르", value: summary.topGenreName),
        ]
        let top = summary.artists[0]
        hero = Hero(
            artist: top,
            rankText: Self.rankText(1),
            captionText: "\(Self.countText(top.count)) · 전체 기록의 \(Self.percent(top.count, of: summary.totalCount))%"
        )
        rows = summary.artists.enumerated().dropFirst().map { index, artist in
            Row(
                artist: artist,
                rankText: Self.rankText(index + 1),
                countText: Self.countText(artist.count),
                ratio: Double(artist.count) / Double(max(top.count, 1))
            )
        }
    }

    static func rankText(_ rank: Int) -> String {
        rank < 10 ? "0\(rank)" : "\(rank)"
    }

    static func countText(_ count: Int) -> String { "\(count)곡" }

    private static func percent(_ count: Int, of total: Int) -> Int {
        guard total > 0 else { return 0 }
        return Int((Double(count) / Double(total) * 100).rounded())
    }
}
