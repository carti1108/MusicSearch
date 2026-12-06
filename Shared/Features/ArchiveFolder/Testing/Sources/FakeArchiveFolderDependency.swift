import SharedArchiveDomain
import SharedFeatureArchiveFolderInterface

@MainActor
public final class FakeArchiveFolderDependency: ArchiveFolderDependency {
    public let fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase

    public init(fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase) {
        self.fetchSmartFoldersUseCase = fetchSmartFoldersUseCase
    }
}
