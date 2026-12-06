import SharedFeatureGenreCrateInterface

@MainActor
public final class FakeGenreCrateViewFactory: GenreCrateViewFactory {
    public private(set) var views: [FakeGenreCrateView] = []

    public init() {}

    public func makeGenreCrateView() -> any GenreCrateViewContract {
        let view = FakeGenreCrateView()
        views.append(view)
        return view
    }
}
