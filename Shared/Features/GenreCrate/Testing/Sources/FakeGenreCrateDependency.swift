import SharedCrateDomain
import SharedFeatureGenreCrateInterface

@MainActor
public final class FakeGenreCrateDependency: GenreCrateDependency {
    public let fetchGenreCrateUseCase: any FetchGenreCrateUseCase

    public init(fetchGenreCrateUseCase: any FetchGenreCrateUseCase) {
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
    }
}
