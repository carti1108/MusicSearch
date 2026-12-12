import RIBs
import SharedFeatureGenreMapInterface

/// 받은 상태를 기록하는 가짜 화면. `GenreMapViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적는다.
@MainActor
public final class FakeGenreMapView: StateViewContract {
    public var onAction: (@MainActor (GenreMapViewAction) -> Void)?
    public private(set) var states: [GenreMapViewState] = []
    public var state: GenreMapViewState? { states.last }

    public init() {}

    public func render(_ state: GenreMapViewState) { states.append(state) }
}
