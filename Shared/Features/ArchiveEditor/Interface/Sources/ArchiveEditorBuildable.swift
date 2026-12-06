import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveEditorBuildable: Buildable {
    /// - Parameter editing: 고칠 항목. 새 기록이면 nil(ARC-004).
    func build(listener: any ArchiveEditorListener, editing: ArchiveItem?) -> any ViewableRouting
}
