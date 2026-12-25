import RIBs
import SharedFeatureSearchInterface

public final class SearchBuilder: Builder<any SearchDependency>, SearchBuildable {
    private let viewFactory: any SearchViewFactory

    public init(dependency: any SearchDependency, viewFactory: any SearchViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any SearchListener) -> any SearchRouting {
        let view = viewFactory.makeSearchView()
        let interactor = SearchInteractor(
            presenter: view,
            searchCatalogUseCase: dependency.searchCatalogUseCase,
            sleeper: dependency.sleeper,
            archive: SearchArchiveActions(
                fetchRecordIndex: dependency.fetchArchiveRecordIndexUseCase,
                save: dependency.saveArchiveItemUseCase,
                delete: dependency.deleteArchiveItemUseCase,
                suggestGenres: dependency.suggestGenresUseCase,
                calendar: dependency.archiveCalendar
            ),
            isMusicRecognitionAvailable: dependency.isMusicRecognitionAvailable,
            listener: listener
        )
        return SearchRouter(interactor: interactor, viewController: view)
    }
}
