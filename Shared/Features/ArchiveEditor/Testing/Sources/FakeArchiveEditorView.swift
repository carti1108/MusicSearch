import RIBs
import SharedFeatureArchiveEditorInterface

/// 받은 상태와 슬롯에 놓인 자식을 기록하는 가짜 화면. `ArchiveEditorViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `SlotViewContract`로 적는다.
@MainActor
public final class FakeArchiveEditorView: SlotViewContract {
    public var onAction: (@MainActor (ArchiveEditorViewAction) -> Void)?
    public private(set) var states: [ArchiveEditorViewState] = []
    public private(set) var shown: [(child: any ViewControllable, slot: ArchiveEditorSlot)] = []
    public var state: ArchiveEditorViewState? { states.last }

    public init() {}

    public func render(_ state: ArchiveEditorViewState) { states.append(state) }

    public func show(_ child: any ViewControllable, in slot: ArchiveEditorSlot) { shown.append((child, slot)) }

    public func hide(_ child: any ViewControllable) { shown.removeAll { $0.child === child } }
}
