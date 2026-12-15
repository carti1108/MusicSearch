import RIBs
import SharedFeatureStatsInterface

/// 받은 상태를 순서대로 기록하는 가짜 화면. `StatsViewContract`를 따른다.
@MainActor
public final class FakeStatsView: StateViewContract {
    public var onAction: (@MainActor (StatsViewAction) -> Void)?
    public private(set) var states: [StatsViewState] = []
    public var state: StatsViewState? { states.last }

    public init() {}

    public func render(_ state: StatsViewState) { states.append(state) }
}
