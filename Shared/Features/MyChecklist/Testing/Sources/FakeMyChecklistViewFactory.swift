import SharedFeatureMyChecklistInterface

@MainActor
public final class FakeMyChecklistViewFactory: MyChecklistViewFactory {
    public private(set) var views: [FakeMyChecklistView] = []

    public init() {}

    public func makeMyChecklistView() -> any MyChecklistViewContract {
        let view = FakeMyChecklistView()
        views.append(view)
        return view
    }
}
