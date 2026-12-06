@MainActor
public protocol ArchiveFolderDetailViewFactory: AnyObject {
    func makeArchiveFolderDetailView() -> any ArchiveFolderDetailViewContract
}
