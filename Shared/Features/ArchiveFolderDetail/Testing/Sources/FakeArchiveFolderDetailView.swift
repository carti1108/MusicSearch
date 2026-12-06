import RIBs
import SharedFeatureArchiveFolderDetailInterface

/// 받은 상태를 순서대로 기록하는 가짜 화면. `ArchiveFolderDetailViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적는다.
@MainActor
public final class FakeArchiveFolderDetailView: StateViewContract {
    public var onAction: (@MainActor (ArchiveFolderDetailViewAction) -> Void)?
    public private(set) var states: [ArchiveFolderDetailViewState] = []
    public var state: ArchiveFolderDetailViewState? { states.last }

    public init() {}

    public func render(_ state: ArchiveFolderDetailViewState) { states.append(state) }
}
