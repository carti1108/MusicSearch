import RIBs

@MainActor
public protocol ArchiveFolderBuildable: Buildable {
    func build(listener: any ArchiveFolderListener) -> any ArchiveFolderRouting
}
