import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveInterface

@MainActor
public final class FakeArchiveDependency: ArchiveDependency {
    public let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase
    public let saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase
    public let fetchChecklistUseCase: any FetchChecklistUseCase
    public let fetchCrateUseCase: any FetchCrateUseCase
    public let musicAppPreference: any MusicAppPreference

    public init(
        fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase,
        saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase,
        fetchChecklistUseCase: any FetchChecklistUseCase,
        fetchCrateUseCase: any FetchCrateUseCase,
        musicAppPreference: any MusicAppPreference
    ) {
        self.fetchArchiveOverviewUseCase = fetchArchiveOverviewUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.fetchArchiveDisplayModeUseCase = fetchArchiveDisplayModeUseCase
        self.saveArchiveDisplayModeUseCase = saveArchiveDisplayModeUseCase
        self.fetchChecklistUseCase = fetchChecklistUseCase
        self.fetchCrateUseCase = fetchCrateUseCase
        self.musicAppPreference = musicAppPreference
    }
}
