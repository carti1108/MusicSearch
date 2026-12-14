import RIBs
import SharedFeatureSettingsInterface

/// 받은 상태를 순서대로 기록하는 가짜 화면. `SettingsViewContract`를 따른다.
@MainActor
public final class FakeSettingsView: StateViewContract {
    public var onAction: (@MainActor (SettingsViewAction) -> Void)?
    public private(set) var states: [SettingsViewState] = []
    public var state: SettingsViewState? { states.last }

    public init() {}

    public func render(_ state: SettingsViewState) { states.append(state) }
}
