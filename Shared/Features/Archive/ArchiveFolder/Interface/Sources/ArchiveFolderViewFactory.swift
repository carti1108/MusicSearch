@MainActor
public protocol ArchiveFolderViewFactory: AnyObject {
    func makeArchiveFolderView() -> any ArchiveFolderViewContract
}
