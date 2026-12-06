import SharedFeatureArchiveFolderInterface

@MainActor
public final class FakeArchiveFolderViewFactory: ArchiveFolderViewFactory {
    public private(set) var views: [FakeArchiveFolderView] = []

    public init() {}

    public func makeArchiveFolderView() -> any ArchiveFolderViewContract {
        let view = FakeArchiveFolderView()
        views.append(view)
        return view
    }
}
