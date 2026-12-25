import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureCrateInterface
import SharedSearchDomain

@MainActor
public final class FakeCrateDependency: CrateDependency {
    public let fetchCrateUseCase: any FetchCrateUseCase
    public let removeCrateItemUseCase: any RemoveCrateItemUseCase
    public let findPreviewURLUseCase: any FindPreviewURLUseCase
    public let audioPreviewPlayer: any AudioPreviewPlayer

    public init(
        fetchCrateUseCase: any FetchCrateUseCase,
        removeCrateItemUseCase: any RemoveCrateItemUseCase,
        findPreviewURLUseCase: any FindPreviewURLUseCase,
        audioPreviewPlayer: any AudioPreviewPlayer
    ) {
        self.fetchCrateUseCase = fetchCrateUseCase
        self.removeCrateItemUseCase = removeCrateItemUseCase
        self.findPreviewURLUseCase = findPreviewURLUseCase
        self.audioPreviewPlayer = audioPreviewPlayer
    }
}
