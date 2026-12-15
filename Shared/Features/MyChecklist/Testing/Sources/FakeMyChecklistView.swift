import RIBs
import SharedFeatureMyChecklistInterface

/// 받은 상태를 순서대로 기록하는 가짜 화면. `MyChecklistViewContract`를 따른다.
@MainActor
public final class FakeMyChecklistView: StateViewContract {
    public var onAction: (@MainActor (MyChecklistViewAction) -> Void)?
    public private(set) var states: [MyChecklistViewState] = []
    public var state: MyChecklistViewState? { states.last }

    public init() {}

    public func render(_ state: MyChecklistViewState) { states.append(state) }
}
