import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveFolderDetailBuildable: Buildable {
    func build(listener: any ArchiveFolderDetailListener, folder: FolderItem) -> any ArchiveFolderDetailRouting
}
