@MainActor
public protocol ArchiveEditorViewFactory: AnyObject {
    func makeArchiveEditorView() -> any ArchiveEditorViewContract
}
