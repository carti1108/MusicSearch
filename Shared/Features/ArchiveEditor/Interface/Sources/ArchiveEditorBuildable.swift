import RIBs

@MainActor
public protocol ArchiveEditorBuildable: Buildable {
    func build(listener: any ArchiveEditorListener, start: ArchiveEditorStart) -> any ViewableRouting
}
