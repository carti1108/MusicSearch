import RIBs

@MainActor
public protocol ArchiveBuildable: Buildable {
    func build(listener: any ArchiveListener) -> any ViewableRouting
}
