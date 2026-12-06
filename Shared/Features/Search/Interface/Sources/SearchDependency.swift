import RIBs
import SharedCommonDomain
import SharedSearchDomain

@MainActor
public protocol SearchDependency: Dependency {
    var searchCatalogUseCase: any SearchCatalogUseCase { get }
    var sleeper: any Sleeper { get }
}
