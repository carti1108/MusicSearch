@MainActor
public protocol StatsViewFactory: AnyObject {
    func makeStatsView() -> any StatsViewContract
}
