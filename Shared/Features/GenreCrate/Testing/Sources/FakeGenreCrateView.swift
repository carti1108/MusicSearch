import RIBs
import SharedFeatureGenreCrateInterface

/// 받은 상태를 순서대로 기록하는 가짜 크레이트 화면. `GenreCrateViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적는다.
@MainActor
public final class FakeGenreCrateView: StateViewContract {
    public var onAction: (@MainActor (GenreCrateViewAction) -> Void)?
    public private(set) var states: [GenreCrateViewState] = []
    public var state: GenreCrateViewState? { states.last }

    public init() {}

    public func render(_ state: GenreCrateViewState) { states.append(state) }
}
