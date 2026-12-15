import SharedArchiveDomain
import SharedFeatureMyChecklistInterface

@MainActor
public final class FakeMyChecklistDependency: MyChecklistDependency {
    public let fetchChecklistUseCase: any FetchChecklistUseCase
    public let saveChecklistUseCase: any SaveChecklistUseCase
    public let archiveItemIDGenerator: any ArchiveItemIDGenerator

    public init(
        fetchChecklistUseCase: any FetchChecklistUseCase,
        saveChecklistUseCase: any SaveChecklistUseCase,
        archiveItemIDGenerator: any ArchiveItemIDGenerator
    ) {
        self.fetchChecklistUseCase = fetchChecklistUseCase
        self.saveChecklistUseCase = saveChecklistUseCase
        self.archiveItemIDGenerator = archiveItemIDGenerator
    }
}
