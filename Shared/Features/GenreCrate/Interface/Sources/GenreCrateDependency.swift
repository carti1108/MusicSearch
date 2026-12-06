import RIBs
import SharedCrateDomain

@MainActor
public protocol GenreCrateDependency: Dependency {
    var fetchGenreCrateUseCase: any FetchGenreCrateUseCase { get }
}
