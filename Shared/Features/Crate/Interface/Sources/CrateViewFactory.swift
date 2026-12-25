@MainActor
public protocol CrateViewFactory: AnyObject {
    func makeCrateView() -> any CrateViewContract
}
