import SharedFeatureSearchInterface

@MainActor
public final class FakeSearchViewFactory: SearchViewFactory {
    public private(set) var views: [FakeSearchView] = []

    public init() {}

    public func makeSearchView() -> any SearchViewContract {
        let view = FakeSearchView()
        views.append(view)
        return view
    }
}
