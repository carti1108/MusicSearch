import SharedFeatureArchiveFolderDetailInterface

@MainActor
public final class FakeArchiveFolderDetailViewFactory: ArchiveFolderDetailViewFactory {
    public private(set) var views: [FakeArchiveFolderDetailView] = []

    public init() {}

    public func makeArchiveFolderDetailView() -> any ArchiveFolderDetailViewContract {
        let view = FakeArchiveFolderDetailView()
        views.append(view)
        return view
    }
}
