import SharedFeatureCrateInterface

@MainActor
public final class FakeCrateViewFactory: CrateViewFactory {
    public private(set) var views: [FakeCrateView] = []

    public init() {}

    public func makeCrateView() -> any CrateViewContract {
        let view = FakeCrateView()
        views.append(view)
        return view
    }
}
