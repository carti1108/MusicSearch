import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveFolderDetailBuildable: Buildable {
    func build(
        listener: any ArchiveFolderDetailListener,
        folder: FolderItem,
        presentation: ArchiveFolderDetailPresentation
    ) -> any ArchiveFolderDetailRouting
}

public extension ArchiveFolderDetailBuildable {
    /// 아카이브 탭 위에 쌓는 폴더 상세.
    func build(listener: any ArchiveFolderDetailListener, folder: FolderItem) -> any ArchiveFolderDetailRouting {
        build(listener: listener, folder: folder, presentation: .stack)
    }
}
