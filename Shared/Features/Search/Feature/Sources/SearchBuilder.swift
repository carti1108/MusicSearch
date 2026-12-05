import RIBs
import SharedFeatureSearchInterface

public final class SearchBuilder: Builder<any SearchDependency>, SearchBuildable {
    private let viewFactory: any SearchViewFactory

    public init(dependency: any SearchDependency, viewFactory: any SearchViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any SearchListener) -> any ViewableRouting {
        let view = viewFactory.makeSearchView()
        let interactor = SearchInteractor(
            presenter: view,
            searchCatalogUseCase: dependency.searchCatalogUseCase,
            sleeper: dependency.sleeper,
            listener: listener
        )
        return ViewableRouter<SearchInteractor, any SearchViewContract>(interactor: interactor, viewController: view)
    }
}
