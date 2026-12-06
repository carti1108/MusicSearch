@MainActor
public protocol GenreCrateViewFactory: AnyObject {
    func makeGenreCrateView() -> any GenreCrateViewContract
}
