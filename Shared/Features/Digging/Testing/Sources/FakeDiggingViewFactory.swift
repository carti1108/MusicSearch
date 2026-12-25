import SharedFeatureDiggingInterface

@MainActor
public final class FakeDiggingViewFactory: DiggingViewFactory {
    public private(set) var views: [FakeDiggingView] = []

    public init() {}

    public func makeDiggingView() -> any DiggingViewContract {
        let view = FakeDiggingView()
        views.append(view)
        return view
    }
}
