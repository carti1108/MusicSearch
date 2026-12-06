import RIBs
import SharedFeatureSearchInterface

/// 받은 상태를 순서대로 기록하는 가짜 검색 화면. `SearchViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적고 연관 타입은 멤버에서 추론시킨다.
@MainActor
public final class FakeSearchView: StateViewContract {
    public var onAction: (@MainActor (SearchViewAction) -> Void)?
    public private(set) var states: [SearchViewState] = []
    public var state: SearchViewState? { states.last }

    public init() {}

    public func render(_ state: SearchViewState) { states.append(state) }
}
