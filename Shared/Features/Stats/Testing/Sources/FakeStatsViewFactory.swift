import SharedFeatureStatsInterface

@MainActor
public final class FakeStatsViewFactory: StatsViewFactory {
    public private(set) var views: [FakeStatsView] = []

    public init() {}

    public func makeStatsView() -> any StatsViewContract {
        let view = FakeStatsView()
        views.append(view)
        return view
    }
}
