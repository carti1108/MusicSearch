import RIBs
import SharedFeatureArchiveFolderInterface

/// 받은 상태를 순서대로 기록하는 가짜 화면. `ArchiveFolderViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적는다.
@MainActor
public final class FakeArchiveFolderView: StateViewContract {
    public var onAction: (@MainActor (ArchiveFolderViewAction) -> Void)?
    public private(set) var states: [ArchiveFolderViewState] = []
    public var state: ArchiveFolderViewState? { states.last }

    public init() {}

    public func render(_ state: ArchiveFolderViewState) { states.append(state) }
}
