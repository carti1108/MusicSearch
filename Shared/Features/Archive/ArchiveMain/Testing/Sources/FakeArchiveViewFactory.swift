import SharedFeatureArchiveInterface

@MainActor
public final class FakeArchiveViewFactory: ArchiveViewFactory {
    public private(set) var views: [FakeArchiveView] = []

    public init() {}

    public func makeArchiveView() -> any ArchiveViewContract {
        let view = FakeArchiveView()
        views.append(view)
        return view
    }
}
