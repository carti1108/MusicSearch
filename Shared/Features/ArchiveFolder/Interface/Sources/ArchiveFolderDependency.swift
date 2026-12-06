import RIBs
import SharedArchiveDomain

@MainActor
public protocol ArchiveFolderDependency: Dependency {
    var fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase { get }
}
