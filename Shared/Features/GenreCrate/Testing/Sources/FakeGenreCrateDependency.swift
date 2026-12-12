import SharedArchiveDomain
import SharedCommonDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SharedSearchDomain

@MainActor
public final class FakeGenreCrateDependency: GenreCrateDependency {
    public let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    public let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    public let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    public let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    public let archiveCalendar: any ArchiveCalendar
    public let findPreviewURLUseCase: any FindPreviewURLUseCase
    public let audioPreviewPlayer: any AudioPreviewPlayer

    public init(
        fetchGenreCrateUseCase: any FetchGenreCrateUseCase,
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase,
        archiveCalendar: any ArchiveCalendar,
        findPreviewURLUseCase: any FindPreviewURLUseCase,
        audioPreviewPlayer: any AudioPreviewPlayer
    ) {
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.fetchArchiveRecordIndexUseCase = fetchArchiveRecordIndexUseCase
        self.archiveCalendar = archiveCalendar
        self.findPreviewURLUseCase = findPreviewURLUseCase
        self.audioPreviewPlayer = audioPreviewPlayer
    }
}
