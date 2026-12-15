@MainActor
public protocol ArchiveFolderDetailViewFactory: AnyObject {
    func makeArchiveFolderDetailView(presentation: ArchiveFolderDetailPresentation) -> any ArchiveFolderDetailViewContract
}
