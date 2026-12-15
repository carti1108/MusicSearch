import SharedFeatureArchiveFolderDetailInterface

@MainActor
public final class FakeArchiveFolderDetailViewFactory: ArchiveFolderDetailViewFactory {
    public private(set) var views: [FakeArchiveFolderDetailView] = []
    /// 만든 순서대로 받은 띄우는 방식.
    public private(set) var presentations: [ArchiveFolderDetailPresentation] = []

    public init() {}

    public func makeArchiveFolderDetailView(presentation: ArchiveFolderDetailPresentation) -> any ArchiveFolderDetailViewContract {
        presentations.append(presentation)
        let view = FakeArchiveFolderDetailView()
        views.append(view)
        return view
    }
}
