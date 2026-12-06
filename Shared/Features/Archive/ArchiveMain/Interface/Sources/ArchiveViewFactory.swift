@MainActor
public protocol ArchiveViewFactory: AnyObject {
    func makeArchiveView() -> any ArchiveViewContract
}
