import SharedFeatureArchiveEditorInterface

@MainActor
public final class FakeArchiveEditorViewFactory: ArchiveEditorViewFactory {
    public private(set) var views: [FakeArchiveEditorView] = []

    public init() {}

    public func makeArchiveEditorView() -> any ArchiveEditorViewContract {
        let view = FakeArchiveEditorView()
        views.append(view)
        return view
    }
}
