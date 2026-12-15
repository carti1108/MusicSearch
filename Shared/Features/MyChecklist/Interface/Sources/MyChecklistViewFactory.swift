@MainActor
public protocol MyChecklistViewFactory: AnyObject {
    func makeMyChecklistView() -> any MyChecklistViewContract
}
