import SharedCommonDomain
import SharedFeatureSearchInterface
import SharedSearchDomain

@MainActor
public final class FakeSearchDependency: SearchDependency {
    public let searchCatalogUseCase: any SearchCatalogUseCase
    public let sleeper: any Sleeper

    public init(searchCatalogUseCase: any SearchCatalogUseCase, sleeper: any Sleeper) {
        self.searchCatalogUseCase = searchCatalogUseCase
        self.sleeper = sleeper
    }
}
