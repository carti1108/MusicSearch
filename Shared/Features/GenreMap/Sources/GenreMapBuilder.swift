import RIBs
import SharedFeatureGenreMapInterface

public final class GenreMapBuilder: Builder<any GenreMapDependency>, GenreMapBuildable {
    private let viewFactory: any GenreMapViewFactory

    public init(dependency: any GenreMapDependency, viewFactory: any GenreMapViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any GenreMapListener) -> any GenreMapRouting {
        let view = viewFactory.makeGenreMapView()
        let interactor = GenreMapInteractor(
            presenter: view,
            fetchGenreMapSnapshotUseCase: dependency.fetchGenreMapSnapshotUseCase,
            listener: listener
        )
        return GenreMapRouter(interactor: interactor, viewController: view, genreCrateBuilder: dependency.genreCrateBuilder)
    }
}
