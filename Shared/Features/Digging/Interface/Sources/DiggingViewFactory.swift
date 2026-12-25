@MainActor
public protocol DiggingViewFactory: AnyObject {
    func makeDiggingView() -> any DiggingViewContract
}
