import RIBs
import SharedFeatureArchiveEditorInterface

/// 받은 상태를 기록하는 가짜 화면. `ArchiveEditorViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적는다.
@MainActor
public final class FakeArchiveEditorView: StateViewContract {
    public var onAction: (@MainActor (ArchiveEditorViewAction) -> Void)?
    public private(set) var states: [ArchiveEditorViewState] = []
    public var state: ArchiveEditorViewState? { states.last }

    public init() {}

    public func render(_ state: ArchiveEditorViewState) { states.append(state) }
}
